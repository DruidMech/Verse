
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
            Deactivate<public>():void

        (InEntity:entity).FindDescendantActivatables<public>()<transacts>:[]activatable=
            for:
                Comp : InEntity.FindDescendantComponents(component)
                Activatable := activatable[Comp]
            do:
                Activatable

    # Related to gameplay mechanics
    ForGameplay<public> := module:
        using { /Verse.org/Simulation }
        using { /Verse.org/SpatialMath }

        damage_params<public> := struct<concrete>:
            @editable
            DamageInterval:float = 0.5

            @editable
            DamageAmount:float = 5.0

            @editable
            IsPeriodic:logic = true

        IdentityTransform<public>():transform=
            transform:
                Translation := vector3{}
                Rotation := rotation{}
                Scale := vector3:
                    Forward := 1.0
                    Left := 1.0
                    Up := 1.0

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
    
    # For the Orb System
    Orbs<public> := module:
        using { /Verse.org/Simulation }
        using { /Verse.org/Colors }
        using { /Verse.org/SceneGraph }

        # Enum for orb and energy colors
        orb_color<public> := enum:
            blue,
            yellow,
            red,
            purple,
            none
        
        # Struct for holding orb color information
        orb_color_data<public> := struct<concrete>:

            @editable
            OrbColor<public> : orb_color = orb_color.none

            @editable
            LightColor : color = color{}

            @editable
            DarkColor : color = color{}

            @editable
            MinAlpha : float = 0.0

            @editable
            MaxAlpha : float = 1.0
        
        orb_color_config<public> := class<final_super>(component):

            @editable
            OrbColors<public>:[]orb_color_data = array{}

            GetOrbColorData<public>(InOrbColor:orb_color)<decides><transacts>:orb_color_data=
                first:
                    Data : OrbColors
                    Data.OrbColor = InOrbColor
                do:
                    Data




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
        energy<public> := class(kontraption_tag) {}

