# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. KontUtils.Activatables

# Anything that activates its descendant/ancestor entities will trigger this component to broadcast its objective
objective_component<public> := class<final_super>(component, activatable):
    ObjectiveAchieved<public>:event() = event(){}
    ObjectiveLost<public>:event() = event(){}
    
    Activate<override>():void = ObjectiveAchieved.Signal()
    Deactivate<override>():void = ObjectiveLost.Signal()

