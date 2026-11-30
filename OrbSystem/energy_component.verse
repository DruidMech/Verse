# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. KontUtils.Orbs

energy_component<public> := class<final_super>(component):

    @editable
    var OrbColor<public>:orb_color = orb_color.none
