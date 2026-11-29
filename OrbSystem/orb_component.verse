# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. Shared.Materials

orb_component<public> := class<final_super>(interactable_component):

    @editable
    OrbMat:?MI_Orb = false

    OnSucceeded(Agent:agent):void = spawn. OnAgentInteract(Agent)
    OnAgentInteract(Agent:agent)<suspends>:void=
        Sleep(0.0)
        Print("Agent interacted.")

    OnSimulate<override>()<suspends>:void =
        SucceededEvent.Subscribe(OnSucceeded)

