
KontUtils<public> := module:

    # For scene events
    ForEvents<public> := module:
        using { /Verse.org/SceneGraph }

        query_hit_event<public> := class(scene_event):
            Hit<public>:?overlap_hit

    # For Fortnite-specific utilities
    ForFortnite<public> := module:
        using { /Verse.org/SceneGraph }
        using { /Fortnite.com/Characters }

        (InEntity:entity).FindFortCharacter<public>()<decides><reads>:fort_character=
            first:
                Comp : InEntity.GetComponents()
                FortChar := fort_character[Comp]
            do:
                FortChar

    # Related to the activatable interface
    Activatables<public> := module:
        using { /Verse.org/SceneGraph }

        activatable<public> := interface:
            Activate<public>():void

        (InEntity:entity).FindDescendantActivatables<public>()<transacts>:[]activatable=
            for:
                Comp : InEntity.FindDescendantComponents(component)
                Activatable := activatable[Comp]
            do:
                Activatable

    # Related to gameplay mechanics
    ForGameplay<public> := module:
        using { /Verse.org/Simulation }

        damage_params<public> := struct<concrete>:
            @editable
            DamageInterval:float = 0.5

            @editable
            DamageAmount:float = 5.0

            @editable
            IsPeriodic:logic = true

    # For tag specific functionality
    ForTags<public> := module:
        using { /Verse.org/SceneGraph }
        using { /Verse.org/Simulation/Tags }

        (InEntity:entity).GetDescCompsFromEntityWithTag<public>(
            TagType:castable_subtype(tag), 
            CompType:castable_subtype(component))<transacts>:[]CompType=
                for:
                    Ent : InEntity.FindDescendantEntitiesWithTag(TagType)
                    Comp : Ent.FindDescendantComponents(CompType)
                do:
                    Comp


KontTags<public> := module:
    using { /Verse.org/Simulation/Tags }

    kontraption_tag := class(tag) {}

    Gameplay<public> := module:
        overlap_volume<public> := class(kontraption_tag) {}
        spawn_location<public> := class(kontraption_tag) {}
        looping_sound<public> := class(kontraption_tag) {}
        burst_sound<public> := class(kontraption_tag) {}
        looping_particle<public> := class(kontraption_tag) {}
        burst_particle<public> := class(kontraption_tag) {}

    ForOrbs<public> := module:
        orb_mesh<public> := class(kontraption_tag) {}

