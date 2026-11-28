# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/SceneGraph/KeyframedMovement }
using { /Verse.org/Colors }

using. KontUtils.Activatables
using. KontUtils.ForFortnite
using. KontTags.Gameplay
using. KontUtils.ForTags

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

    @editable # cm/s
    ProjectileVelocity:float = 50.0

    @editable # cm
    ProjectileDistance:float = 200.0

    @editable
    EasingFunction:easing_function = linear_easing_function{}

    @editable
    ProjectileDamage:float = 5.0

    var TargetTransform:transform = transform{}

    var HasExploded:logic = false

    OnEntityEntered(InEntity:entity):void=
        if (HasExploded?). return
        if (FortChar := InEntity.FindFortCharacter[]):
            FortChar.Damage(ProjectileDamage)
        Explode()

    ComputeDuration(InVelocity:float, InDistance:float)<computes>:float=
        InDistance / InVelocity

    BuildKeyframeDelta(
        Duration:float, 
        Current:transform, 
        Target:transform, 
        ?EasingFunc:easing_function = linear_easing_function{}):keyframed_movement_delta=
            keyframed_movement_delta:
                Duration := Duration
                Easing := EasingFunc
                Transform := transform:
                    Translation := Target.Translation - Current.Translation
                    Rotation := Target.Rotation * Current.Rotation.Invert()
                    Scale := vector3{}

    Explode():void=
        Print("Boom!")
        set HasExploded = true

        for:
            LoopingParticleComp : Entity.GetDescCompsFromEntityWithTag(looping_particle, particle_system_component)
            BurstParticleComp : Entity.GetDescCompsFromEntityWithTag(burst_particle, particle_system_component)
            LoopingSoundComp : Entity.GetDescCompsFromEntityWithTag(looping_sound, sound_component)
            BurstSoundComp : Entity.GetDescCompsFromEntityWithTag(burst_sound, sound_component)
            MoveComp : Entity.FindDescendantComponents(keyframed_movement_component)
        do:
            LoopingParticleComp.Stop()
            BurstParticleComp.Play()
            LoopingSoundComp.Stop()
            BurstSoundComp.Play()
            MoveComp.Stop()

        spawn{ RemoveProjectile() }

    RemoveProjectile()<suspends>:void=
        Sleep(1.0)
        Entity.RemoveFromParent()

    Activate<override>():void=
        CalculateTarget()
        Duration := ComputeDuration(ProjectileVelocity, ProjectileDistance)

        if (MovementComp := Entity.GetComponent[keyframed_movement_component]):
            CurrentTransform := Entity.GetLocalTransform()
            KeyframeDelta := BuildKeyframeDelta(Duration, CurrentTransform, TargetTransform, ?EasingFunc:=EasingFunction)
            MovementComp.SetKeyframes(array{ KeyframeDelta }, oneshot_keyframed_movement_playback_mode{} )
            MovementComp.Play()
            MovementComp.FinishedEvent.Subscribe(Explode)
        
        for:
            Ent : Entity.FindDescendantEntitiesWithTag(overlap_volume)
            OverlapComp := Ent.GetComponent[mesh_component]
        do:
            OverlapComp.EntityEnteredEvent.Subscribe(OnEntityEntered)


    CalculateTarget():void=
        OwningTransform := Entity.GetLocalTransform()
        set TargetTransform.Rotation = OwningTransform.Rotation
        set TargetTransform.Scale = OwningTransform.Scale

        OwningRotation := OwningTransform.Rotation
        Forward := OwningRotation.GetForwardAxis()
        set TargetTransform.Translation = OwningTransform.Translation + Forward * ProjectileDistance

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        Print("OnBeginSimulation")

    OnSimulate<override>()<suspends>:void =
        if (not Entity.GetComponent[keyframed_movement_component]):
            KFMC := keyframed_movement_component{ Entity := Entity }
            Entity.AddComponents(array{ KFMC })

