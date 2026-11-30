# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. KontUtils.Activatables

<#>
    Can have a variable number of objectives, and only completes
        when they are all completed.
    Objectives can be lost, and activatables will be deactivated when that happens.
objectives_achieved_component<public> := class<final_super>(component):

    @editable
    ObjectiveEntities:[]entity = array{}

    StateChangedEvent:event() = event(){}
    var IsObjectiveAchieved:[]logic = array{}
    var IsCurrentlyUnlocked:logic = false

    Lock():void=
        set IsCurrentlyUnlocked = false
        for (Act : Entity.FindDescendantActivatables()). Act.Deactivate()

    Unlock():void=
        set IsCurrentlyUnlocked = true
        for (Act : Entity.FindDescendantActivatables()). Act.Activate()

    GetAchievedCount():int=
        var AchievedCount:int = 0
        for (Status : IsObjectiveAchieved, Status?):
            set AchievedCount += 1
        AchievedCount

    GetObjectiveComponents():[]objective_component=
        for:
            ObjEnt : ObjectiveEntities
            ObjComp := first (Comp : ObjEnt.FindDescendantComponents(objective_component)). Comp
        do:
            ObjComp

    MonitorObjective(Index:int, ObjComp:objective_component)<suspends>:void=
        loop:
            race:
                block:
                    ObjComp.ObjectiveAchieved.Await()
                    if (set IsObjectiveAchieved[Index] = true):
                block:
                    ObjComp.ObjectiveLost.Await()
                    if (set IsObjectiveAchieved[Index] = false):
            StateChangedEvent.Signal()

    OnSimulate<override>()<suspends>:void=
        ObjectiveComponents := GetObjectiveComponents()
        TotalObjectives := ObjectiveComponents.Length

        set IsObjectiveAchieved = for (I := 0..TotalObjectives-1) do false

        # Spawn a separate async worker for each objective
        for (Index -> ObjComp : ObjectiveComponents):
            spawn. MonitorObjective(Index, ObjComp)
        
        loop:
            CurrentAchievedCount := GetAchievedCount()

            if (CurrentAchievedCount >= TotalObjectives, not IsCurrentlyUnlocked?):
                Unlock()
            else if (CurrentAchievedCount < TotalObjectives, IsCurrentlyUnlocked?):
                Lock()
            
            StateChangedEvent.Await()

