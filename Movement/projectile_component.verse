# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }

using. KontUtils.Activatables

<#>
    Uses keyframed movement to launch a projectile toward an end location.
        * End location is calculated upon launch
        * It is calculated according to owning entity's forward direction
    Calculates the keyframed movement's duration based on a desired velocity
    Calls Explode() when either:
        * movement reaches the end location, or:
        * an overlap was detected with the projectile's overlap mesh
    
    Assumes owning entity is a Projectile prefab with the following hierarchy:
        * this component (projectile_component)
        * transform component
        * keyframed_movement_component (creates one if it doesn't exist)
        * an entity with an overlap sphere mesh and an overlap_volume tag
        * an entity with a looping sound effect and the looping_sound tag
        * an entity with a burst sound effect and the burst_sound tag
        * an entity with a burst effect and the burst_particle tag
        * an entity with a looping effect and the looping_particle tag
projectile_component<public> := class<final_super>(component, activatable):

    DebugDraw : debug_draw = debug_draw{}

    @editable
    ProjectileVelocity:float = 50.0

    @editable
    ProjectileDistance:float = 20.0

    var TargetTransform:transform = transform{}

    Activate<override>():void=
        CalculateTarget()
        DebugDraw.DrawSphere(TargetTransform.Translation, ?Radius:=10.0, ?DrawDurationPolicy:=debug_draw_duration_policy.Persistent)

    CalculateTarget():void=
        OwningTransform := Entity.GetGlobalTransform()
        set TargetTransform.Rotation = OwningTransform.Rotation
        set TargetTransform.Scale = OwningTransform.Scale

        OwningRotation := OwningTransform.Rotation
        Forward := OwningRotation.GetForwardAxis()
        set TargetTransform.Translation = OwningTransform.Translation + Forward * ProjectileDistance

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        Print("OnBeginSimulation")

    OnSimulate<override>()<suspends>:void =
        {}

