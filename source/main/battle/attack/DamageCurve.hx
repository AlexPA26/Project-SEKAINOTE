package main.battle.attack;

typedef KeyPoint =
{
    var distance:Float;
    var damage:Float;
}

typedef HitEvaluation =
{
    var isMiss:Bool;
    var damagePercent:Float; // 0.0 to 1.0
    var distance:Float;
    var isLate:Bool;
}

class DamageCurve
{
    // Configurable keypoints (distance -> damage fraction)
    // Early hits: hit_point hasn't reached target yet (distance from target > 0)
    public static var earlyPoints:Array<KeyPoint> = [
        { distance: 0.0,   damage: 1.00 },
        { distance: 10.0,  damage: 1.00 },
        { distance: 20.0,  damage: 0.90 },
        { distance: 40.0,  damage: 0.75 },
        { distance: 60.0,  damage: 0.40 },
        { distance: 80.0,  damage: 0.30 },
        { distance: 100.0, damage: 0.20 }
    ];

    public static var maxEarlyDistance:Float = 100.0;

    // Late hits: hit_point has traveled past the target (distance past target > 0)
    public static var latePoints:Array<KeyPoint> = [
        { distance: 0.0,  damage: 1.00 },
        { distance: 20.0, damage: 0.60 },
        { distance: 40.0, damage: 0.30 },
        { distance: 50.0, damage: 0.00 }
    ];

    public static var maxLateDistance:Float = 50.0;

    /**
     * Evaluates a hit based on signed distance:
     * signedDistance = hitPointX - targetX (for right-to-left travel)
     * positive => early (hasn't reached target yet)
     * negative => late (has passed target)
     */
    public static function evaluate(signedDistance:Float):HitEvaluation
    {
        var isLate:Bool = signedDistance < 0;
        var dist:Float = Math.abs(signedDistance);

        if (isLate)
        {
            if (dist > maxLateDistance)
            {
                return { isMiss: true, damagePercent: 0.0, distance: dist, isLate: true };
            }
            var dmg = interpolate(dist, latePoints);
            return { isMiss: (dmg <= 0), damagePercent: dmg, distance: dist, isLate: true };
        }
        else
        {
            if (dist > maxEarlyDistance)
            {
                return { isMiss: true, damagePercent: 0.0, distance: dist, isLate: false };
            }
            var dmg = interpolate(dist, earlyPoints);
            return { isMiss: false, damagePercent: dmg, distance: dist, isLate: false };
        }
    }

    /**
     * Smooth piecewise linear interpolation between configured keypoints
     */
    static function interpolate(dist:Float, points:Array<KeyPoint>):Float
    {
        if (points.length == 0) return 0.0;
        if (dist <= points[0].distance) return points[0].damage;
        if (dist >= points[points.length - 1].distance) return points[points.length - 1].damage;

        for (i in 0...points.length - 1)
        {
            var p1 = points[i];
            var p2 = points[i + 1];

            if (dist >= p1.distance && dist <= p2.distance)
            {
                var t = (dist - p1.distance) / (p2.distance - p1.distance);
                return p1.damage + t * (p2.damage - p1.damage);
            }
        }

        return 0.0;
    }
}

