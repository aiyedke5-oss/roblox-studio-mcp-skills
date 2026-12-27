# Driver input and vehicle physics

Inspect the place's authority mode and locate the one owner of drivetrain input. A simple VehicleSeat can drive motors linked through rigid parts. A steering knuckle or articulated suspension may break that path. For a custom rig, avoid running built-in drive logic and a second controller against the same motor.

## Assemble and measure

1. Weld fixed body panels to the chassis. Keep steering knuckles and spinning wheels as separate moving assemblies. Check for stray anchors, duplicate welds across moving joints, excessive decorative mass and tire collisions with the chassis. Test tire contact with the ground after collision filtering.
2. Align each pair of hinge attachments at the axle with coincident origins and matching X axes. Set the drive hinge to Motor and give it finite `MotorMaxTorque` and `MotorMaxAcceleration`. Set the steering hinge to Servo with bounded `AngularSpeed`, `ServoMaxTorque` and angle limits. Verify the sign of each driven wheel with the chassis raised. Mirrored axes may require opposite signs.
3. For conventional distributed physics, inspect network ownership with a passenger entering first. On the server check `CanSetNetworkOwnership()` before a deliberate ownership change. Choose driver ownership for responsiveness only when the design tolerates client simulation. Restore the intended ownership policy on exit, including `SetNetworkOwnershipAuto()` for previously automatic assemblies. Recheck ownership after reassembly. Validate lap order, rewards and collisions independently of driver-reported transforms.
4. For `Workspace.AuthorityMode` set to Server, follow the connected Studio server-authority guide. Use simulated InputActions and rollback-safe state in the shared simulation. Keep external grants and effects out of replayed steps. The following stateful server adapter targets conventional physics.

## Bind a custom server controller

Install [VehicleInput](../assets/templates/VehicleInput.luau) in ServerScriptService. Create one instance per verified seat occupancy. The server chooses radius in studs, top target speed in studs per second, steering limit in degrees and timeout in seconds. This example exercises its unit conversions.

```luau
--!strict
local VehicleInput = require(script.Parent.VehicleInput)
local controls = VehicleInput(2, 60, 32, 0.5)
assert(controls.submit(1, 1, 1, -0.5))
local spin, turn = controls.sample(1.1)
assert(spin == 30 and turn == -16)
controls.close()
local stopped, centered = controls.sample(1.2)
assert(stopped == 0 and centered == 0)
```

- On the server derive the driver from the seat's live `Occupant` and character. Check that the Humanoid is alive, still seated and belongs to the engine-supplied caller. Bind a fresh session identifier on every seat change, including a remount by the same player. Invalidate the previous instance immediately.
- Use a per-player request budget before decoding. Accept exactly the session ID, increasing sequence, throttle and steering. Reject a mismatched session before calling `submit(os.clock(), sequence, throttle, steer)`. Axes must be finite values in −1 through 1. Invalid packets leave the last accepted deadline unchanged. Send bounded periodic refreshes while driving, even at constant input.
- Sample on the server before physics steps and apply only changed targets. Set the motor's `AngularVelocity` to signed speed divided by wheel radius in radians per second, and the servo's `TargetAngle` in degrees. The module already performs these conversions. A target of zero can brake a powered motor. Choose a separate torque policy if the vehicle should coast.
- On dismount, death, driver replacement or removal, call `close()`, write neutral outputs immediately, disconnect the old callbacks and restore ownership. Sequence checks only apply within one session.

Test acceleration, reverse, steering at both stops, a slope, lost refreshes, delayed packets after a driver swap and an empty seat. Record commanded and measured speed separately. Check server physics cost and client jitter with several vehicles. A pure module test establishes input behavior only.
