package main;

import flixel.group.FlxGroup.FlxTypedGroup;
import main.ui.*;
import main.player.*;
import main.battle.*;
import main.sound.*;

import flixel.tweens.FlxTween;
import flixel.FlxState;
import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.text.FlxText;

class PlayState extends FlxState
{
	var player:main.player.PlayerOverworld;
	var bg = new FlxSprite();
	var battleBG:NormalBattleBG;
	var gameCamera:Camera;
	var dialogueBox:DialogueNormal;
	
	var playerBattle:PlayerBattle;
	var activeEnemyBattle:EnemyBattle;
	
	var fadeBattleBG:Float = 0.5;
	var battleInfo:FlxText;

	var enemies:FlxTypedGroup<EnemyOverworld>;
	var currentOverworldEnemy:EnemyOverworld;

	var debugText:FlxText;
	var battleMusic:BattleSoundManager;

	public var isOnDialogue:Bool = false;
	public var isOnBattle:Bool = false;
	var isReturning:Bool = false;

	override public function create()
	{
		FlxG.sound.cache(AssetPaths.start_fight02__ogg);
		FlxG.sound.cache(AssetPaths.normal_battle__ogg);
		FlxG.sound.cache(AssetPaths.jevil_battle__ogg);

		super.create();

		bg = new FlxSprite();
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.GRAY, true);
		add(bg);

		player = new PlayerOverworld(this);
		player.screenCenter();
		add(player);

		enemies = new FlxTypedGroup<EnemyOverworld>();
		add(enemies);

		gameCamera = new Camera(player, 1.0);
		FlxG.cameras.reset(gameCamera);
		gameCamera.setBounds(0, 0, 960, 720);

		debugText = new FlxText(10, 10, 0, "Press C to Test Dialogue Box\nPress N to Spawn an enemy\nPress B to end active Battle", 16);
		debugText.setFormat("assets/fonts/deltarune.otf", 16, FlxColor.WHITE);
		debugText.scrollFactor.set(0, 0);
		add(debugText);
	}

	override public function update(elapsed:Float)
    {
		if (FlxG.keys.justPressed.TAB) FlxG.debugger.drawDebug = true;
        if (FlxG.keys.justPressed.C) createDialogue();
		if (FlxG.keys.justPressed.N)
		{
			var facing = player.lastFacing;

			switch (facing)
			{
				case UP: var rudinn = new EnemyOverworld(player.x, player.y - 150, "rudinn_dummy"); enemies.add(rudinn);
				case DOWN: var rudinn = new EnemyOverworld(player.x, player.y + 150, "rudinn_dummy"); enemies.add(rudinn);
				case LEFT: var rudinn = new EnemyOverworld(player.x - 150, player.y, "rudinn_dummy"); enemies.add(rudinn);
				case RIGHT: var rudinn = new EnemyOverworld(player.x + 150, player.y, "rudinn_dummy"); enemies.add(rudinn);
				default:

			}
			
			
		}

		super.update(elapsed);

		if (!isOnDialogue)
		{
			FlxG.overlap(player, enemies, triggerBattle);
		}
    }

    function triggerBattle(p:PlayerOverworld, e:EnemyOverworld):Void
    {
        e.kill(); 
        
        openSubState(new BattleSubState(p, e));
    }

	function createDialogue():Void
	{
		if (isOnDialogue || isOnBattle) return;

		isOnDialogue = true;
		debugText.visible = false;

		dialogueBox = new main.ui.DialogueNormal(this);
		dialogueBox.cameras = [FlxG.camera];
		add(dialogueBox);

		var lines:Array<String> =
		[
			"* This is a test\n* DIALOGUE LINES OMG\n* 3rd line Woah",
			"* Test test test\n* Deltarune clone?",
			"* Never finishing this (surely)"
		];

		dialogueBox.say(lines, function()
		{
			if (dialogueBox != null)
			{
				this.remove(dialogueBox, true);
				dialogueBox.destroy();
				dialogueBox = null;
				isOnDialogue = false;
			}
			debugText.visible = true;
		});
	}





}