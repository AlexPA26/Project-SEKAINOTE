package main.battle.effects;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;

class HitEffect extends FlxSpriteGroup
{
    public function new(centerX:Float, centerY:Float, damagePercent:Float = 1.0)
    {
        super();

        // 1. Central flash ring
        var flash = new FlxSprite(centerX - 40, centerY - 40);
        flash.makeGraphic(80, 80, FlxColor.TRANSPARENT, true);
        
        // Draw cross / slash / spark in white/cyan
        var slashColor = damagePercent >= 0.8 ? FlxColor.WHITE : FlxColor.CYAN;
        var slash = new FlxSprite(centerX - 50, centerY - 6);
        slash.makeGraphic(100, 12, slashColor, true);
        slash.angle = 45;
        add(slash);

        FlxTween.tween(slash.scale, { x: 1.5, y: 0.1 }, 0.25, {
            ease: FlxEase.cubeOut,
            onComplete: function(_) {
                slash.destroy();
            }
        });

        // 2. Burst particles
        var particleCount = Math.round(6 + (damagePercent * 8));
        for (i in 0...particleCount)
        {
            var p = new FlxSprite(centerX, centerY);
            var size = FlxG.random.int(4, 8);
            p.makeGraphic(size, size, (i % 2 == 0) ? FlxColor.WHITE : FlxColor.CYAN);
            add(p);

            var angle = (i / particleCount) * (Math.PI * 2) + FlxG.random.float(-0.2, 0.2);
            var dist = FlxG.random.float(40, 90) * (0.6 + damagePercent * 0.4);
            var targetX = centerX + Math.cos(angle) * dist;
            var targetY = centerY + Math.sin(angle) * dist;

            FlxTween.tween(p, { x: targetX, y: targetY, alpha: 0 }, 0.35 + FlxG.random.float(0, 0.15), {
                ease: FlxEase.quadOut,
                onComplete: function(_) {
                    p.destroy();
                }
            });
        }

        // Clean up group after particles finish
        FlxTween.num(0, 1, 0.55, {
            onComplete: function(_) {
                destroy();
            }
        });
    }
}

