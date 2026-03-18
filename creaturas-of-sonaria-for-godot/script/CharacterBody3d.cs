using Godot;
using System;

public partial class CreatureController : CharacterBody3D
{
	// --- Estadísticas de la Criatura ---
	[Export] public float MaxHunger = 100f;
	[Export] public float GrowthSpeed = 0.01f;

	private float _currentHunger;
	private float _growthPercent = 0.1f;

	// --- Variables de Movimiento y Cámara ---
	[Export] public float Speed = 5.0f;
	[Export] public float JumpVelocity = 4.5f;
	[Export] public float MouseSensitivity = 0.003f; // Sensibilidad del ratón

	private SpringArm3D _springArm;

	public override void _Ready()
	{
		_currentHunger = MaxHunger;
		UpdateVisualScale();

		// Buscamos el nodo SpringArm3D en la escena
		_springArm = GetNode<SpringArm3D>("SpringArm3D");

		// Bloqueamos y ocultamos el cursor del ratón en la pantalla
		Input.MouseMode = Input.MouseModeEnum.Captured;
	}

	// Usamos _UnhandledInput para detectar el movimiento del ratón
	public override void _UnhandledInput(InputEvent @event)
	{
		if (@event is InputEventMouseMotion mouseMotion)
		{
			// Rotamos la criatura entera de izquierda a derecha (Eje Y)
			RotateY(-mouseMotion.Relative.X * MouseSensitivity);

			// Rotamos solo el SpringArm de arriba a abajo (Eje X)
			_springArm.RotateX(-mouseMotion.Relative.Y * MouseSensitivity);

			// Limitamos la cámara para que no dé la vuelta completa (Clamp)
			Vector3 springArmRotation = _springArm.Rotation;
			springArmRotation.X = Mathf.Clamp(springArmRotation.X, -Mathf.Pi / 4, Mathf.Pi / 4); // Entre -45 y 45 grados
			_springArm.Rotation = springArmRotation;
		}

		// Para salir del juego con la tecla Escape
		if (@event.IsActionPressed("ui_cancel"))
		{
			Input.MouseMode = Input.MouseModeEnum.Visible;
			GetTree().Quit();
		}
	}

	public override void _PhysicsProcess(double delta)
	{
		float d = (float)delta;
		Vector3 velocity = Velocity;

		// --- 1. Lógica de Crecimiento ---
		_currentHunger = MathF.Max(0, _currentHunger - 0.5f * d);
		if (_currentHunger > 20f && _growthPercent < 1.0f)
		{
			_growthPercent += GrowthSpeed * d;
			UpdateVisualScale();
		}

		// --- 2. Lógica de Gravedad y Salto ---
		if (!IsOnFloor())
		{
			velocity += GetGravity() * d;
		}


		if (Input.IsActionJustPressed("press_space") && IsOnFloor())
		{
			velocity.Y = JumpVelocity;
		}

		// --- 3. Lógica de Movimiento con WASD ---
		// Cambiamos los inputs por los que acabamos de crear en el Mapa de Entrada
		Vector2 inputDir = Input.GetVector("press_a", "press_d", "press_w", "press_s");
		
		// Importante: Transform.Basis asegura que te muevas hacia donde está mirando la criatura
		Vector3 direction = (Transform.Basis * new Vector3(inputDir.X, 0, inputDir.Y)).Normalized();
		
		if (direction != Vector3.Zero)
		{
			velocity.X = direction.X * Speed;
			velocity.Z = direction.Z * Speed;
		}
		else
		{
			velocity.X = Mathf.MoveToward(Velocity.X, 0, Speed);
			velocity.Z = Mathf.MoveToward(Velocity.Z, 0, Speed);
		}

		Velocity = velocity;
		MoveAndSlide();
	}

	private void UpdateVisualScale()
	{
		Scale = Vector3.One * _growthPercent;
	}
}
