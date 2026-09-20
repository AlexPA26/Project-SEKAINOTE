package;

import main.PlayState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxGame;
import openfl.display.FPS;
import openfl.display.Sprite;
import lime.app.Application;
import openfl.Lib;

class Main extends Sprite
{
	public function new()
	{
		super();

		FlxSprite.defaultAntialiasing = false;
		var gameWidth:Int = 960;
		var gameHeight:Int = 720;
		var initialState = PlayState;
		var debugState = PlayState;
		var zoom:Float = 1;
		var refreshRate:Int = Lib.current.stage.window.displayMode.refreshRate;
		if (refreshRate <= 0) refreshRate = 60;
		var updateFramerate:Int = refreshRate;
		var drawFramerate:Int = refreshRate;
		var skipSplash:Bool = true;
		var startFullscreen:Bool = false;

		addChild(new FlxGame(gameWidth, gameHeight, initialState, updateFramerate, drawFramerate, skipSplash, startFullscreen));

		FlxG.sound.volumeUpKeys = [];
		FlxG.sound.volumeDownKeys = [];
		FlxG.sound.muteKeys = [];
		flixel.FlxG.autoPause = false;
	}
}
