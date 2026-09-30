package main.battle.attack.enemy.attacks;

import flixel.FlxG;
import flixel.FlxSprite;
import main.battle.attack.enemy.BaseAttackPattern;
import main.battle.attack.enemy.bullets.ProyectilesCommon.ProyectileJewel;
import main.battle.attack.enemy.bullets.ProyectilesCommon.ProyectileSpade;
import main.battle.data.PartyMemberData;

class RudinnJewelAttack extends BaseAttackPattern
{
    var spawnTimer:Float = 0;
    var spawnInterval:Float = 0.5;
    var bulletSpeed:Float = 150.0;
    var waveCounter:Int = 0;

    public function new(arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData)
    {
        super(arena, soul, data, target);
        duration = 6.0;
        baseDamage = (data != null && data.damage != null) ? data.damage : 26;
    }

    override public function start():Void
    {
        super.start();
        spawnTimer = 0.2;
    }

    override public function updatePattern(elapsed:Float):Void
    {
        spawnTimer += elapsed;

        if (spawnTimer >= spawnInterval)
        {
            spawnTimer = 0;
            spawnJewelWave();
        }
    }

    function spawnJewelWave():Void
    {
        waveCounter++;
        var soulCenter = getSoulCenter();

        var spawnX = FlxG.random.float(arena.x + 20, arena.x + arena.width - 20);
        var spawnY = arena.y - 20;

        var jewel = new ProyectileJewel(spawnX, spawnY, 8, baseDamage);
        jewel.autoAngle = true;

        if (waveCounter % 2 == 0)
        {
            var angleRad = Math.atan2(soulCenter.y - spawnY, soulCenter.x - spawnX);
            jewel.velocity.x = Math.cos(angleRad) * bulletSpeed;
            jewel.velocity.y = Math.sin(angleRad) * bulletSpeed;
        }
        else
        {
            jewel.velocity.x = FlxG.random.float(-30, 30);
            jewel.velocity.y = bulletSpeed * 0.9;
        }

        addBullet(jewel);
    }
}

class RudinnSpadeSwarm extends BaseAttackPattern
{
    var spawnTimer:Float = 0;
    var spawnInterval:Float = 0.65;
    var bulletSpeed:Float = 130.0;
    var sideToggle:Bool = false;

    public function new(arena:FlxSprite, soul:FlxSprite, data:Dynamic, ?target:PartyMemberData)
    {
        super(arena, soul, data, target);
        duration = 6.0;
        baseDamage = (data != null && data.damage != null) ? data.damage : 22;
    }

    override public function start():Void
    {
        super.start();
        spawnTimer = 0.3;
    }

    override public function updatePattern(elapsed:Float):Void
    {
        spawnTimer += elapsed;

        if (spawnTimer >= spawnInterval)
        {
            spawnTimer = 0;
            spawnSpadeWave();
        }
    }

    function spawnSpadeWave():Void
    {
        sideToggle = !sideToggle;
        var soulCenter = getSoulCenter();

        var spawnX = sideToggle ? (arena.x - 25) : (arena.x + arena.width + 10);
        var spawnY = FlxG.random.float(arena.y + 15, arena.y + arena.height - 35);

        var spade = new ProyectileSpade(spawnX, spawnY, 8, baseDamage);
        spade.autoAngle = true;

        // Angle towards player with slight variance
        var targetY = soulCenter.y + FlxG.random.float(-20, 20);
        var angleRad = Math.atan2(targetY - spawnY, soulCenter.x - spawnX);

        spade.velocity.x = Math.cos(angleRad) * bulletSpeed;
        spade.velocity.y = Math.sin(angleRad) * bulletSpeed;

        addBullet(spade);
    }
}