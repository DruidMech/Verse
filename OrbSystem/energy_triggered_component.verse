# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }

using. KontUtils.Activatables

<#>
    Listens to an EnergyReceived event and calls Activate on descendant components
        * EnergyTrigger must be an entity with an orb_component
energy_triggered_component<public> := class<final_super>(component):

    @editable
    EnergyTrigger:?entity = false

    OnSimulate<override>()<suspends>:void =
        if:
            Trigger := EnergyTrigger?
            OrbComp := first (Comp : Trigger.FindDescendantComponents(orb_component)). Comp
        then:
            loop:
                race:
                    block:
                        OrbComp.ReceivedEnergy.Await()
                        for (Act : Entity.FindDescendantActivatables()):
                            Act.Activate()
                    block:
                        OrbComp.LostEnergy.Await()
                        for (Act : Entity.FindDescendantActivatables()):
                            Act.Deactivate()

