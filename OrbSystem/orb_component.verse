# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. Shared.Materials
using. KontTags.ForOrbs
using. DungeonKit.Meshes.DevTools

orb_component<public> := class<final_super>(interactable_component):

    @editable
    OrbMat:?MI_Orb = false

    AssignOrbMaterial()<decides><transacts>:void=
        first:
            SphereEnt : Entity.FindDescendantEntitiesWithTag(orb_mesh)
            Mesh := SphereEnt.GetComponent[SM_Sphere_25]
            Mat := OrbMat?
        do:
            set Mesh.Material_0 = Mat


    OnSucceeded(Agent:agent):void = spawn. OnAgentInteract(Agent)
    OnAgentInteract(Agent:agent)<suspends>:void=
        Sleep(0.0)
        Print("Agent interacted.")

    OnSimulate<override>()<suspends>:void =
        SucceededEvent.Subscribe(OnSucceeded)

        AssignOrbMaterial[] or false

