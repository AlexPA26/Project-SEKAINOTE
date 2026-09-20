package main.battle;

import main.background.CircusBackground;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class NormalBattleBG extends FlxSpriteGroup
{
    var bg:FlxSprite;
    var front:FlxBackdrop;
    var back:FlxBackdrop;
    var blackCover:FlxSprite;
    var circusShader:shaders.JevilCircusBG;

    public var rotatingCircus:CircusBackground;

    public function new(battleType:String = "normal")
    {
        super();

        var colorBack:FlxColor = FlxColor.TRANSPARENT;
        var colorFront:FlxColor = FlxColor.TRANSPARENT;
        var specialBattle:Bool = (battleType == "jevil");

        if (!specialBattle)
        {
            bg = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
            bg.scale.set(FlxG.width, FlxG.height);
            bg.updateHitbox();
            bg.scrollFactor.set(0, 0);
            add(bg);
        }

        switch (battleType)
        {
            case "special":
                colorBack = 0xFF1A0515;
                colorFront = 0xFF330A2A;

            case "boss":
                colorBack = 0xFF1A0000;
                colorFront = 0xFF330000;

            case "jevil":
                specialBattle = true;

                var circus = new FlxBackdrop(AssetPaths.circusBG__png, XY);
                circus.loadGraphic(AssetPaths.circusBG__png, false);
                circus.screenCenter();
                circus.setGraphicSize(FlxG.width + (FlxG.width / 2), FlxG.height);
                circus.updateHitbox();
                circus.screenCenter();
                circus.scrollFactor.set(0, 0);

                circusShader = new shaders.JevilCircusBG();
                if (circus != null) circus.shader = circusShader;
                add(circus);

                FlxTween.tween(circus, {alpha: 1}, 4, {ease: flixel.tweens.FlxEase.quadOut});

                rotatingCircus = new CircusBackground();
                rotatingCircus.ceilingY = -375;
                rotatingCircus.floorY = -50;
                rotatingCircus.innerCenterHeight = -135;
                rotatingCircus.ceilingInnerCenterHeight = -300;
                rotatingCircus.floorPitchAngle = 25;
                rotatingCircus.rotationSpeed = 90;
                add(rotatingCircus);

            case "normal" | _:
                colorBack = 0xFF090311;
                colorFront = 0xFF130821;
        }

        if (!specialBattle)
        {
            var tileSprite = new FlxSprite(0, 0, AssetPaths.bgBattle_normal__png);
            var bakedGrid = new FlxSprite();
            bakedGrid.makeGraphic(512, 512, FlxColor.TRANSPARENT, true);
            
            for (tilesX in 0...8)
            {
                for (tilesY in 0...8)
                {
                    bakedGrid.stamp(tileSprite, tilesX * 64, tilesY * 64);
                }
            }

            back = new FlxBackdrop(bakedGrid.graphic, XY, 0, 0);
            back.scrollFactor.set(0, 0);
            back.velocity.set(20, 15);
            back.color = colorBack;
            add(back);

            front = new FlxBackdrop(bakedGrid.graphic, XY, 0, 0);
            front.scrollFactor.set(0, 0);
            front.velocity.set(-40, -40);
            front.color = colorFront;
            add(front);
        }

        blackCover = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
        blackCover.scale.set(FlxG.width, FlxG.height);
        blackCover.updateHitbox();
        blackCover.scrollFactor.set(0, 0);
        blackCover.alpha = 0;
        add(blackCover);
    }

    public function fadeIn(duration:Float):Void
    {
        blackCover.alpha = 1;
        FlxTween.tween(blackCover, {alpha: 0}, duration);
    }

    public function fadeOut(duration:Float):Void
    {
        FlxTween.num(1.0, 0.0, duration, {}, function(value:Float)
        {
            if (bg != null) bg.alpha = value;
            if (back != null) back.alpha = value;
            if (front != null) front.alpha = value;
            blackCover.alpha = value;
        });
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

		if (circusShader != null)
		{
			circusShader.update(elapsed);
		}
    }
}