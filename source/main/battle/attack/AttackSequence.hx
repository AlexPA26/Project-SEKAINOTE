package main.battle.attack;

import main.battle.effects.DamageText;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.group.FlxGroup;
import flixel.util.FlxTimer;
import main.battle.EnemyBattle;
import main.battle.attack.DamageCurve.HitEvaluation;
import main.battle.data.PartyMemberData;
import main.battle.effects.HitEffect;
import main.player.PlayerBattle;

class AttackSequence extends FlxGroup
{
    var partyAttackers:Array<PartyMemberData>;
    var targetEnemy:EnemyBattle;
    var playerBattle:PlayerBattle;
    var onCompleteCallback:Void->Void;

    var tracks:Array<AttackTrackUI> = [];
    var resolvedCount:Int = 0;
    var isSequenceEnded:Bool = false;

    public function new(attackers:Array<PartyMemberData>, enemy:EnemyBattle, player:PlayerBattle, onComplete:Void->Void)
    {
        super();
        this.partyAttackers = attackers;
        this.targetEnemy = enemy;
        this.playerBattle = player;
        this.onCompleteCallback = onComplete;

        trace("AttackSequence created with " + partyAttackers.length + " attackers");

        // Build attack tracks for each attacking party member
        for (i in 0...partyAttackers.length)
        {
            var member = partyAttackers[i];
            var startDelay = i * 0.75; // 0.75s staggered delay for subsequent members
            
            var track = new AttackTrackUI(member.id, i, startDelay, 420.0);
            track.onHit = function(eval:HitEvaluation)
            {
                handleHitResolution(member, eval);
            };
            add(track);
            tracks.push(track);
        }
    }

    function handleHitResolution(member:PartyMemberData, eval:HitEvaluation):Void
    {
        // 1. Play attacker "attack" animation
        if (playerBattle != null)
        {
            playerBattle.playAnim("attack", true);
            FlxG.sound.play(AssetPaths.sword_swing__ogg, 1, false);
        }

        var charDmgColor:FlxColor = switch (member.id)
        {
            case "susie": 0xFFFF33CC;
            case "ralsei": 0xFF00FF44;
            default: 0xFF00E5FF;
        };

        // 2. Resolve damage and hit reactions
        new FlxTimer().start(0.5, function(timer:FlxTimer)
        {
            var textStartY = targetEnemy.y - 50;
            var enemyCenterX = targetEnemy.x + (targetEnemy.width / 2);

            if (!eval.isMiss && targetEnemy != null)
            {
                var baseAttack = member.getEffectiveAttack();
                var damage = Math.round(baseAttack * eval.damagePercent);
                if (damage < 1 && eval.damagePercent > 0) damage = 1;

                targetEnemy.takeDamage(damage);
                FlxG.sound.play(AssetPaths.enemy_damage__ogg, 0.85, false);

                var shakeIntensity = 0.004 + (0.012 * eval.damagePercent);
                var shakeDuration = 0.2;
                FlxG.camera.shake(shakeIntensity, shakeDuration);

                // Spawn hit particle pop over enemy
                var enemyCenterX = targetEnemy.x + (targetEnemy.width / 2);
                var enemyCenterY = targetEnemy.y + (targetEnemy.height / 2);
                var hitPop = new HitEffect(enemyCenterX, enemyCenterY, eval.damagePercent);
                add(hitPop);

                // Enemy hurt animation and 1-second horizontal tween
                targetEnemy.playHurt(1.0);

                var dmgText = new DamageText(enemyCenterX, textStartY, Std.string(damage), charDmgColor);
                add(dmgText);

                trace("Attacked: " + targetEnemy.enemyId + " for " + damage + " dmg (" + Math.round(eval.damagePercent * 100) + "%)");
            }
            else
            {
                var missText = new DamageText(enemyCenterX, textStartY, "MISS", 0xFFFFFFFF);
                add(missText);
                trace("Attack missed!");
            }
        });

        resolvedCount++;

        // When all attackers have struck, wait for animations then finish sequence
        if (resolvedCount >= partyAttackers.length)
        {
            new FlxTimer().start(1.1, function(_)
            {
                finishSequence();
            });
        }
    }

    function finishSequence():Void
    {
        if (isSequenceEnded) return;
        isSequenceEnded = true;

        if (playerBattle != null)
        {
            playerBattle.playAnim("idleBattle");
        }

        for (track in tracks)
        {
            track.endTrack(0.25);
        }

        new FlxTimer().start(0.3, function(_)
        {
            destroy();
            if (onCompleteCallback != null)
            {
                onCompleteCallback();
            }
        });
    }
}
