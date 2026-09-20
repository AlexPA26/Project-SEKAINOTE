package main.sound;

import flixel.FlxG;
import haxe.Json;
import openfl.Assets;

typedef TrackData =
{
    var name:String;
    var file:String;
    var loop:Bool;
    var loop_start:Float;
    var loop_end:Float;
}

typedef LoopJson =
{
    var track:TrackData;
}

class BattleSoundManager
{
    var loopStartMs:Float = 0;
    var loopEndMs:Float = 0;
    var isCustomLoop:Bool = false;

    public function new(type:String, volume:Float = 0.85, ?onMusicStart:Void->Void)
    {
        FlxG.signals.preUpdate.add(updateLoop);

        var battleType = type;
        var vol = volume;

        if (FlxG.sound.music != null)
        {
            FlxG.sound.music.fadeOut(0.5, function(_) { FlxG.sound.music.stop(); });
        }

        switch (battleType)
        {
            case "normal":
            {
                var introSfx = FlxG.sound.play(AssetPaths.start_fight02__ogg, vol, false);

                if (introSfx != null)
                {
                    introSfx.onComplete = function()
                    {
                        startBattleMusic("normal_battle", AssetPaths.normal_battle__ogg, vol, onMusicStart);
                    };
                }
                else
                {
                    startBattleMusic("normal_battle", AssetPaths.normal_battle__ogg, vol, onMusicStart);
                }
            }

            case "jevil":
            {
                var introSfx = FlxG.sound.play(AssetPaths.start_fight02__ogg, vol, false);

                if (introSfx != null)
                {
                    introSfx.onComplete = function()
                    {
                        startBattleMusic("jevil_battle", AssetPaths.jevil_battle__ogg, vol, onMusicStart);
                    };
                }
                else
                {
                    startBattleMusic("jevil_battle", AssetPaths.jevil_battle__ogg, vol, onMusicStart);
                }

            }
        }
    }

    function startBattleMusic(trackId:String, assetPath:String, vol:Float, onMusicStart:Void->Void):Void
    {
        var rawJson:String = Assets.getText(AssetPaths.battle_loop__json);
        var json:LoopJson = Json.parse(rawJson);

        if (json.track.name == trackId && json.track.loop)
        {
            isCustomLoop = true;
            
            loopStartMs = json.track.loop_start * 1000;
            loopEndMs = json.track.loop_end * 1000;
        }

        FlxG.sound.playMusic(assetPath, vol, true);
        
        if (FlxG.sound.music != null)
        {
            FlxG.sound.music.volume = vol;

            if (isCustomLoop)
            {
                FlxG.sound.music.loopTime = loopStartMs;
            }
        }

        if (onMusicStart != null) onMusicStart();
    }

    function updateLoop():Void
    {
        if (isCustomLoop && FlxG.sound.music != null && FlxG.sound.music.playing)
        {
            if (loopEndMs > 0 && FlxG.sound.music.time >= loopEndMs)
            {
                var overflow = FlxG.sound.music.time - loopEndMs;
                FlxG.sound.music.time = loopStartMs + overflow;
            }
        }
    }

    public function destroy():Void
    {
        FlxG.signals.preUpdate.remove(updateLoop);
    }
}