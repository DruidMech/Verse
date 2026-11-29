# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. KontUtils.Orbs
using. OrbSystem
using. Shared.Materials

<#> 
    Used to smoothly change color parameters on an MI_Orb material 
    Owning entity must have an orb_component
color_changer_component<public> := class<final_super>(component):

    @editable
    InterpDuration:float = 0.25

    GetOrbColor()<decides><transacts>:orb_color = Entity.GetComponent[orb_component].OrbColor
    StartFadeOut<public>(OrbMat:MI_Orb)<suspends>:void = StartMaterialFade(OrbMat, 1.0, 0.0)
    StartFadeIn<public>(OrbMat:MI_Orb)<suspends>:void = StartMaterialFade(OrbMat, 0.0, 1.0)

    StartMaterialFade(OrbMat:MI_Orb, StartAlpha:float, FinishAlpha:float)<suspends>:void=
        var InterpParam:float = 0.0

        loop:
            DeltaTime := TickEvents.PrePhysics.Await()
            set InterpParam += DeltaTime / InterpDuration
            set OrbMat.Alpha = Lerp(StartAlpha, FinishAlpha, InterpParam)
            if (InterpParam >= 1.0). break
            Sleep(0.0)


