Config = {}

Config.CarWashes = {
    {
        coords = vector3(26.5, -1392.0, 29.33),
        heading = 180.0,
        blip = {
            sprite = 100,
            colour = 37,
            scale = 0.8,
            label = 'Royal Car Wash'
        },
        marker = {
            type = 1,
            size = vector3(8.0, 8.0, 1.0),
            color = {r = 0, g = 150, b = 255, a = 100}
        },
        washZone = {
            coords = vector3(28.83, -1391.95, 29.36),
            radius = 4.0
        },
        ped = {
            model = 'a_m_y_business_02',
            coords = vector4(51.13, -1398.01, 29.39, 276.49)
        }
    },
    {
        coords = vector3(167.1, -1719.4, 29.3),
        heading = 180.0,
        blip = {
            sprite = 100,
            colour = 37,
            scale = 0.8,
            label = 'Royal Car Wash'
        },
        marker = {
            type = 1,
            size = vector3(8.0, 8.0, 1.0),
            color = {r = 0, g = 150, b = 255, a = 100}
        },
        washZone = {
            coords = vector3(167.1, -1719.4, 29.3),
            radius = 4.0
        },
        ped = {
            model = 'a_m_y_business_02',
            coords = vector4(161.1, -1719.0, 29.3, 90.0)
        }
    }
}

Config.WashTypes = {
    {
        label = 'Basic Wash',
        price = 50,
        description = 'Basic exterior cleaning',
        duration = 15000,
        dirtRemoval = 0.8
    },
    {
        label = 'Premium Wash',
        price = 100,
        description = 'Full exterior and interior cleaning',
        duration = 25000,
        dirtRemoval = 1.0
    },
    {
        label = 'Deluxe Wash',
        price = 150,
        description = 'Complete detailing service',
        duration = 35000,
        dirtRemoval = 1.0,
        repairDamage = true
    }
}

Config.Animations = {
    washDict = 'timetable@floyd@clean_kitchen@base',
    washAnim = 'base',
    washFlags = 1
}

Config.Effects = {
    particleDict = 'core',
    particleName = 'water_splash_vehicle',
    particleScale = 3.0,
    -- Optional second effect for stronger water spray (set to nil to disable)
    sprayDict = 'core',
    sprayName = 'water_cannon_spray',
    sprayScale = 2.5
}

Config.JobRestriction = false
Config.AllowedJobs = {'mechanic', 'cardealer'}
Config.MaxDistance = 50.0
Config.InteractionDistance = 3.0
