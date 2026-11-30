# Copyright Epic Games, Inc. All Rights Reserved.

using { /Verse.org }
using { /Verse.org/Native }
using { /Verse.org/SceneGraph }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using { /Verse.org/SpatialMath }

using. Shared.Materials
using. KontTags.ForOrbs
using. DungeonKit.Meshes.DevTools
using. KontUtils.Orbs
using. KontUtils.ForGameplay

<#>
    Interaction component for orbs
        * Owning entity needs a mesh (with collision)
        * Orb mesh must have the orb_mesh tag
        * Orb mesh must be a SM_Sphere_25
        * Owning entity must have an orb_color_config
        * OrbMat is set to MI_Orb in the details panel
    Upon interaction, either moves its energy to the fort character,
        or takes energy from the fort character. Colors must match
    Owning entity can have energy or start without energy
    An entity with an energy_component attached to the owning entity
        is what constitutes "having energy"

orb_component<public> := class<final_super>(interactable_component):

    ReceivedEnergy<public> : event() = event(){}
    LostEnergy<public> : event() = event(){}

    @editable
    OrbColor<public>:orb_color = orb_color.none

    @editable
    OrbMat:?MI_Orb = false

    FindColorChangeComp()<decides><transacts>:Managers.color_changer_component=
        first:
            ColorChangeComp : Entity.FindDescendantComponents(Managers.color_changer_component)
        do:
            ColorChangeComp

    AssignOrbMaterial()<decides><transacts>:void=
        first:
            SphereEnt : Entity.FindDescendantEntitiesWithTag(orb_mesh)
            Mesh := SphereEnt.GetComponent[SM_Sphere_25]
            Mat := OrbMat?

            ColorConfig : Entity.FindDescendantComponents(orb_color_config)
            OrbColorData := ColorConfig.GetOrbColorData[OrbColor]
            Alpha := if ( FindEnergy[Entity] ) then OrbColorData.MaxAlpha else OrbColorData.MinAlpha
        do:
            set Mesh.Material_0 = Mat
            set Mat.LightColor = OrbColorData.LightColor
            set Mat.DarkColor = OrbColorData.DarkColor
            set Mat.Alpha = Alpha
    
    FindEnergy(InEntity:entity)<decides><transacts>:entity=
        first (Ent : InEntity.FindDescendantEntitiesWithTag(energy)). Ent

    AddEnergy(Energy:entity):void=
        SphereOrigin := entity_origin{ Entity := Entity }
        Entity.AddEntities(array{ Energy })
        Energy.SetOrigin(SphereOrigin)
        Energy.SetLocalTransform(IdentityTransform())
        ReceivedEnergy.Signal()

    MoveEnergyToFortChar(FortChar:fort_character, Energy:entity):void=
        if:
            FortEnt := FortChar.GetEntity[]
            FortOrigin := entity_origin{ Entity := FortEnt}
        then:
            FortEnt.AddEntities(array{ Energy })
            Energy.SetOrigin(FortOrigin)

            NewTransform := transform:
                Translation := vector3{Up:=50.0}
                Rotation := rotation{}
                Scale := Energy.GetLocalTransform().Scale
            Energy.SetLocalTransform(NewTransform)
            LostEnergy.Signal()

    OnSucceeded(Agent:agent):void = spawn. OnAgentInteract(Agent)
    OnAgentInteract(Agent:agent)<suspends>:void=
        Sleep(0.0)
        if (FortChar := Agent.GetFortCharacter[], ColorChangeComp := FindColorChangeComp[], Mat := OrbMat?):
            if:
                OrbEnergy := FindEnergy[Entity] # energy exists on this orb
                not FindEnergy[FortChar.GetEntity[]] # FortChar doesn't have any energy
            then:
                MoveEnergyToFortChar(FortChar, OrbEnergy)
                spawn. ColorChangeComp.StartFadeOut(Mat)
            else if:
                FortCharEnergy := FindEnergy[FortChar.GetEntity[]] # FortChar has energy
                FortEnergyColor := FortCharEnergy.GetComponent[energy_component].OrbColor
                FortEnergyColor = OrbColor
            then: # add enegy to this orb. Send event to anyone listening
                AddEnergy(FortCharEnergy)
                spawn. ColorChangeComp.StartFadeIn(Mat)

    OnSimulate<override>()<suspends>:void =
        SucceededEvent.Subscribe(OnSucceeded)

        AssignOrbMaterial[] or false

