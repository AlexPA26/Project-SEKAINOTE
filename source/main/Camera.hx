package main;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;

class Camera extends FlxCamera
{
    public function new(target:FlxObject, lerp:Float = 1.0)
    {
        super(0, 0, FlxG.width, FlxG.height);

        follow(target, LOCKON, lerp);

        pixelPerfectRender = true;
    }


    public function setBounds(x:Float, y:Float, width:Float, height:Float):Void
    {
        setScrollBoundsRect(x, y, width, height, true);
    }
}