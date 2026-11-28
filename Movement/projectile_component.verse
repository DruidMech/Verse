# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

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
projectile_component<public> := class<final_super>(component):

    OnBeginSimulation<override>():void =
        (super:)OnBeginSimulation()
        Print("OnBeginSimulation")

    OnSimulate<override>()<suspends>:void =
        Print("OnSimulate")

