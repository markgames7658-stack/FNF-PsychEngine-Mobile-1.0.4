package states;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxPoint;
import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import objects.BGSprite;
import states.MainMenuState;
import states.RetroAchievements;
import states.RetroLanguage;

enum OptionType
{
	CHECKBOX;
	NUMBER;
	PERCENTAGE;
	ENUM;
}

typedef CustomOption =
{
	var name:String;
	var description:String;
	var id:String;
	var type:OptionType;
	@:optional var defaultValue:Dynamic;
	@:optional var min:Float;
	@:optional var max:Float;
	@:optional var step:Float;
	@:optional var precision:Int;
	@:optional var enumValues:Map<String, Dynamic>;
	@:optional var defaultEnumKey:String;
	@:optional var available:Bool;
}

class RetroOptionsState extends MusicBeatState
{
	var camMenu:FlxCamera;

	var canUpdate:Bool = false;

	var bgPath:String = "ui/menu/options/WinDOZ";
	var imagePath:String = "ui/menu/options/";
	var curAnim:String = 'anims/default';
	var curPage:String = 'options';
	var curText:String = '';
	var hasUpdatedBgSprite:Bool = false;
	var buttonPosX:Float = 72;
	var buttonOffsetY:Float = -50;
	var dozircShake:Bool = false;
	var dozircShakeIntensity:Float = 0.005;
	var hasChangedButtonPos:Bool = false;
	var isFrontBgFadingIn:Bool = false;
	var isShuttingDown:Bool = false;
	var idleTimer:FlxTimer;
	var sleepStageTimer:FlxTimer;
	var shutdownTimer:FlxTimer;
	var incognitoCloseTimer:FlxTimer;
	var lastMousePos:FlxPoint;
	var canSleep:Bool = true;

	var backBgAlpha:Float = 0.4;
	var windozBg:BGSprite;
	var taskbar:FlxSprite;
	var backBg:FlxSprite;
	var introBg:FlxSprite;
	var introWindozBg:FlxSprite;
	var dozirc:FlxAnimate;
	var dozircShadow:FlxAnimate;
	var dozircCurAnimName:String = 'anims/default';
	var overlay:FlxSprite;
	var windozText:FlxText;
	var windozIntroText:FlxText;
	var signText:FlxText;
	var signArrows:FlxSprite;
	var browser:FlxSprite;
	var browserIcon:FlxSprite;
	var browserText:FlxText;
	var frontBg:FlxSprite;
	var debugText:FlxText;
	var fade:FlxSprite;
	var hasAddedOptions:Bool = false;
	var hasBuilt:Bool = false;

	var taskBarApps:Array<FlxSprite> = new Array<FlxSprite>();
	var browserOpenForApp:Int = -1; // -1 = no app opened
	var appURLs:Map<Int, String> = [
		1 => "infernet.cum",
		2 => "beebay.cash",
		3 => "goredash.eat",
		4 => "atrogram.hate",
		5 => "azobe.me",
		6 => "sinsation.xxx"
	];

	var dozircTweens:Array<FlxTween> = new Array<FlxTween>();
	var browserTweens:Array<FlxTween> = new Array<FlxTween>();
	var browserY:Float = 0;
	var browserIconY:Float = 0;
	var browserTextY:Float = 0;
	var dozircX:Float = 0;
	var dozircY:Float = 0;
	var signTextY:Float = 0;
	var signArrowsY:Float = 0;

	var retroOptions:Array<CustomOption> = new Array<CustomOption>();
	var optionNames:Array<String> = [
		"Preferences",
		"Controls",
		"Lag Adjustment",
		"Clear Save Data",
		"EXIT"
	];
	var optionLabels:Array<FlxText> = new Array<FlxText>();
	var curSelected:Int = 0;
	var prefItems:Array<FlxText> = new Array<FlxText>();
	var prefSelected:Int = 0;
	var prefScrollY:Float = 0;
	var prefDescText:FlxText;
	var controlsText:FlxText;
	var offsetsText:FlxText;
	var frontBgTween:FlxTween;

	public function new()
	{
		super();
		buttonPosX = FlxG.width > 1280 ? 72 : 55;
	}

	override public function create():Void
	{
		super.create();

		camMenu = new FlxCamera();
		camMenu.bgColor.alpha = 0;
		FlxG.cameras.reset(camMenu);
		FlxG.cameras.setDefaultDrawTarget(camMenu, true);

		initRetroOptions();
		hasAddedOptions = false;
		hasUpdatedBgSprite = false;

		var customMenusFlag:Dynamic = getModOption("retroCustomMenus", true);
		canUpdate = (customMenusFlag == null) ? true : Std.isOfType(customMenusFlag, Bool) ? cast customMenusFlag : true;

		idleTimer = new FlxTimer();
		sleepStageTimer = new FlxTimer();
		taskBarApps = new Array<FlxSprite>();
		optionLabels = new Array<FlxText>();
		prefItems = new Array<FlxText>();

		buildSprites();

		if (windozBg != null) add(windozBg);
		if (windozText != null) add(windozText);
		if (backBg != null) add(backBg);
		if (dozirc != null) add(dozirc);
		if (dozircShadow != null) add(dozircShadow);
		if (signText != null) add(signText);
		if (signArrows != null) add(signArrows);
		if (taskbar != null) add(taskbar);
		for (app in taskBarApps)
		{
			if (app != null) add(app);
		}
		if (frontBg != null)
		{
			add(frontBg);
			frontBgTween = FlxTween.tween(frontBg, {alpha: 0}, 1, {type: PINGPONG, ease: FlxEase.quadInOut});
		}

		buildPageUI();
		createPreferences();

		if (browser != null) add(browser);
		if (browserText != null) add(browserText);
		if (browserIcon != null) add(browserIcon);
		if (overlay != null) add(overlay);

		if (introBg != null)
		{
			add(introBg);
			introBg.kill();
		}
		if (introWindozBg != null)
		{
			add(introWindozBg);
			introWindozBg.kill();
		}
		if (windozIntroText != null)
		{
			add(windozIntroText);
			windozIntroText.kill();
		}

		if (fade != null) add(fade);
		if (debugText != null) add(debugText);

		FlxG.mouse.visible = true;
		if (Paths.image('ui/menu/options/cursor') != null)
		{
			#if mobile
			FlxG.mouse.load(Paths.image('ui/menu/options/cursor'), 1.7);
			#else
			FlxG.mouse.load(Paths.image('ui/menu/options/cursor'), 1);
			#end
		}

		adjustButtons();
		setPage('options');

		if (fade != null)
		{
			fade.alpha = 1;
			FlxTween.tween(fade, {alpha: 0}, 1, {ease: FlxEase.quadOut});
		}

		var introPlayed:Dynamic = getModOption('retroOptionsIntroPlayed', false);
		if (introPlayed != true)
		{
			doIntro();
		}
		else
		{
			playMenuMusic();
		}

		hasBuilt = true;
		canSleep = false;
		isShuttingDown = false;
	}

	public function buildSprites():Void
	{
		windozBg = new BGSprite(bgPath, 0, 0, 0, 0);
		if (windozBg.graphic != null) windozBg.setGraphicSize(1216);
		windozBg.scrollFactor.set(0, 0);
		windozBg.screenCenter(X);
		windozBg.cameras = [camMenu];

		taskbar = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), 100, 0xFF2d3131);
		taskbar.screenCenter(X);
		taskbar.scrollFactor.set(0, 0);
		taskbar.y = FlxG.height - 80;
		taskbar.cameras = [camMenu];
		buildApps();

		backBg = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		backBg.screenCenter();
		backBg.alpha = backBgAlpha;
		backBg.scrollFactor.set(0, 0);
		backBg.visible = false;
		backBg.cameras = [camMenu];

		introBg = new FlxSprite(0, 0);
		introBg.makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), 0xFF60dee8);
		introBg.screenCenter();
		introBg.cameras = [camMenu];

		introWindozBg = new FlxSprite(0, 0);
		if (Paths.image(bgPath) != null)
		{
			introWindozBg.loadGraphic(Paths.image(bgPath));
			introWindozBg.setGraphicSize(1320);
		}
		else
		{
			introWindozBg.makeGraphic(1320, 720, 0xFF60dee8);
		}
		introWindozBg.screenCenter();
		introWindozBg.cameras = [camMenu];

		dozirc = new FlxAnimate(0, 0);
		if (Paths.loadAnimateAtlas(dozirc, 'ui/menu/options/dozirc') != null)
		{
			dozirc.setGraphicSize(Std.int(dozirc.width * 1));
			dozirc.anim.addBySymbol('anims/default', 'anims/default', 24);
			dozirc.anim.addBySymbol('anims/sleepy', 'anims/sleepy', 24);
			dozirc.anim.addBySymbol('anims/sleeping', 'anims/sleeping', 24);
			dozirc.anim.addBySymbol('anims/black', 'anims/black', 24);
			dozirc.anim.addBySymbol('anims/oops', 'anims/oops', 24);
			dozirc.anim.addBySymbol('anims/controls', 'anims/controls', 24);
			dozirc.anim.addBySymbol('anims/cofused', 'anims/confused', 24);
			dozirc.anim.addBySymbol('anims/confused', 'anims/confused', 24);
			dozirc.anim.addBySymbol('anims/signAlone', 'anims/signAlone', 24);
			dozirc.anim.addBySymbol('anims/signSmol', 'anims/signAlone', 24);
			dozirc.anim.addBySymbol('anims/down', 'anims/down', 24);
			dozirc.anim.addBySymbol('anims/up', 'anims/up', 24);
			dozirc.anim.addBySymbol('anims/evil', 'anims/evil', 24);
			dozirc.anim.addBySymbol('anims/cpu', 'anims/cpu', 24);
			dozirc.anim.addBySymbol('anims/gpu', 'anims/gpu', 24);
			dozirc.anim.addBySymbol('anims/glasses', 'anims/glasses', 24);
			dozirc.anim.addBySymbol('anims/pause', 'anims/pause', 24);
			dozirc.anim.addBySymbol('anims/online', 'anims/online', 24);
			dozirc.anim.addBySymbol('anims/offline', 'anims/offline', 24);
			dozirc.anim.addBySymbol('anims/low', 'anims/low', 24);
			dozirc.anim.addBySymbol('anims/glow', 'anims/glow', 24);
			dozirc.anim.addBySymbol('anims/clock', 'anims/clock', 24);
			dozirc.anim.addBySymbol('anims/booba', 'anims/clock', 24);
			dozirc.anim.addBySymbol('anims/shake', 'anims/shake', 24);
			dozirc.anim.play('anims/default', false, false, true);
			dozircCurAnimName = 'anims/default';
		}
		else
		{
			dozirc.makeGraphic(320, 320, 0x00000000);
		}
		dozirc.scrollFactor.set(0, 0);
		dozirc.visible = true;
		dozirc.x = FlxG.width - 930;
		dozirc.y = FlxG.height - 500 - 105;
		dozircX = dozirc.x;
		dozircY = dozirc.y;
		dozirc.updateHitbox();
		dozirc.cameras = [camMenu];
		playMenuAnim('default');

		dozircShadow = new FlxAnimate(0, 0);
		if (Paths.loadAnimateAtlas(dozircShadow, 'ui/menu/options/dozirc') != null)
		{
			dozircShadow.setGraphicSize(Std.int(dozircShadow.width * 1));
			dozircShadow.anim.addBySymbol('anims/black', 'anims/black', 24);
			dozircShadow.anim.play('anims/black', false, false, true);
		}
		else
		{
			dozircShadow.makeGraphic(320, 320, 0xFF000000);
		}
		dozircShadow.scrollFactor.set(0, 0);
		dozircShadow.visible = true;
		dozircShadow.x = dozirc.x;
		dozircShadow.y = dozirc.y;
		dozircShadow.alpha = 0;
		dozircShadow.updateHitbox();
		dozircShadow.cameras = [camMenu];

		windozText = new FlxText(0, 0, 0, 'WinDOZ', 60);
		windozText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 60, 0xFFFFFFFF, CENTER);
		windozText.fieldWidth = FlxG.width;
		windozText.screenCenter(X);
		windozText.y = 560;
		windozText.cameras = [camMenu];

		windozIntroText = new FlxText(0, 0, 0, windozText.text, 60);
		windozIntroText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 60, 0xFFFFFFFF, CENTER);
		windozIntroText.fieldWidth = FlxG.width;
		windozIntroText.screenCenter(X);
		windozIntroText.y = windozText.y + 10;
		windozIntroText.cameras = [camMenu];

		signText = new FlxText(0, 0, 0, 'TEST', 1);
		signText.setFormat(Paths.font('DS-DIGIB.TTF'), 150, 0xFF7df1ef, CENTER);
		signText.scrollFactor.set(0, 0);
		signText.fieldWidth = 343;
		signText.x = dozirc.x + 280;
		signText.y = dozirc.y + 405;
		signText.visible = false;
		signTextY = signText.y;
		signText.cameras = [camMenu];

		signArrows = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "anim") != null)
		{
			signArrows.frames = Paths.getSparrowAtlas(imagePath + "anim");
			signArrows.animation.addByPrefix('idle', 'shakeDisabled0', 1, true);
			signArrows.animation.addByPrefix('shake', 'shakeEnabled0', 18, true);
			signArrows.animation.addByPrefix('hazard', 'scrollBadEnabled0', 50, true);
			signArrows.animation.addByPrefix('hazard-off', 'scrollBadDisabled0', 50, true);
			signArrows.animation.play('idle');
		}
		else
		{
			signArrows.makeGraphic(64, 64, 0xFF7df1ef);
		}
		signArrows.x = signText.x + (signText.fieldWidth / 2) - (signArrows.width / 2);
		signArrows.y = signText.y - 120;
		signArrows.scrollFactor.set(0, 0);
		signArrows.updateHitbox();
		signArrows.visible = false;
		signArrowsY = signArrows.y;
		signArrows.cameras = [camMenu];

		browser = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "browser") != null)
		{
			browser.frames = Paths.getSparrowAtlas(imagePath + "browser");
			browser.animation.addByPrefix('normal', '1', 1, true);
			browser.animation.addByPrefix('incognito', '2', 1, true);
			browser.animation.play('normal');
			browser.setGraphicSize(896);
		}
		else
		{
			browser.makeGraphic(896, 512, 0xFFe6eef5);
		}
		browser.scrollFactor.set(0, 0);
		browser.screenCenter();
		browser.y -= 20;
		browser.visible = false;
		browserY = browser.y;
		browser.cameras = [camMenu];

		browserIcon = new FlxSprite(0, 0);
		if (Paths.getSparrowAtlas(imagePath + "browserIcon") != null)
		{
			browserIcon.frames = Paths.getSparrowAtlas(imagePath + "browserIcon");
			browserIcon.animation.addByPrefix('idle', 'idle0', 3, true);
			browserIcon.animation.addByPrefix('hover', 'mouse0', 3, false);
			browserIcon.animation.play('idle');
		}
		else
		{
			browserIcon.makeGraphic(48, 48, 0xFFcc3333);
		}
		browserIcon.x = browser.x + browser.width - (browserIcon.width * 0.65);
		browserIcon.y = browser.y - 13;
		browserIcon.scrollFactor.set(0, 0);
		browserIcon.updateHitbox();
		browserIcon.visible = false;
		browserIconY = browserIcon.y;
		browserIcon.cameras = [camMenu];

		browserText = new FlxText(0, 0, 0, 'youtube.com/@super_eric', 1);
		browserText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 30, 0xFFFFFFFF, LEFT);
		browserText.scrollFactor.set(0, 0);
		browserText.fieldWidth = browser.width - 100;
		browserText.x = browser.x + 90;
		browserText.y = browser.y + 18;
		browserText.visible = false;
		browserTextY = browserText.y;
		browserText.cameras = [camMenu];

		frontBg = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		frontBg.screenCenter();
		frontBg.alpha = 0.15;
		frontBg.scrollFactor.set(0, 0);
		frontBg.cameras = [camMenu];

		fade = new FlxSprite(0, 0).makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.1), FlxColor.BLACK);
		fade.screenCenter();
		fade.alpha = 0;
		fade.scrollFactor.set(0, 0);
		fade.cameras = [camMenu];

		overlay = new FlxSprite(0, 0);
		if (Paths.image(imagePath + "overlay") != null)
		{
			overlay.loadGraphic(Paths.image(imagePath + "overlay"));
			overlay.setGraphicSize(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.09));
		}
		else
		{
			overlay.makeGraphic(Std.int(FlxG.width * 1.1), Std.int(FlxG.height * 1.09), 0x00000000);
		}
		overlay.scrollFactor.set(0, 0);
		overlay.visible = true;
		overlay.screenCenter();
		overlay.cameras = [camMenu];

		RetroAchievements.deleteToasts();
		lastMousePos = FlxPoint.get(FlxG.mouse.screenX, FlxG.mouse.screenY);
	}

	function buildApps():Void
	{
		var path = imagePath + "apps";
		var size = 60;
		var gap = 0;
		var y = taskbar.y + 2;
		var appAnims = ["dozirc", "retro", "hivemine", "insatian", "atrocean", "izzy", "saku", "config"];
		var atlas = Paths.getSparrowAtlas(path);

		for (appAnim in appAnims)
		{
			var app:FlxSprite = new FlxSprite(0, 0);
			if (atlas != null)
			{
				app.frames = atlas;
				app.animation.addByPrefix('idle', appAnim + '0', 3, true);
				app.animation.addByPrefix('press', "mouse" + appAnim + '0', 3, true);
				app.animation.addByPrefix('hover', "press" + appAnim + '0', 3, true);
				app.animation.play('idle');
				app.setGraphicSize(size);
			}
			else
			{
				app.makeGraphic(size, size, 0xFF555555);
			}
			app.scrollFactor.set(0, 0);
			app.x = 90 + gap + (appAnim == "config" ? 5 : 0);
			app.y = y;
			app.updateHitbox();
			app.cameras = [camMenu];
			taskBarApps.push(app);
			gap += size + 20;
		}
	}

	function buildPageUI():Void
	{
		optionLabels = new Array<FlxText>();
		for (i in 0...optionNames.length)
		{
			var label:FlxText = new FlxText(buttonPosX, 160 + i * 72 + buttonOffsetY, 420, optionNames[i], 36);
			label.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 36, 0xFFFFFFFF, LEFT, FlxTextBorderStyle.OUTLINE, 0xFF000000);
			label.borderSize = 2;
			label.scrollFactor.set(0, 0);
			label.cameras = [camMenu];
			add(label);
			optionLabels.push(label);
		}

		prefDescText = new FlxText(buttonPosX, FlxG.height - 170, 560, '', 22);
		prefDescText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 22, 0xFFFFFFFF, LEFT, FlxTextBorderStyle.OUTLINE, 0xFF000000);
		prefDescText.borderSize = 2;
		prefDescText.scrollFactor.set(0, 0);
		prefDescText.visible = false;
		prefDescText.cameras = [camMenu];
		add(prefDescText);

		controlsText = new FlxText(buttonPosX, 140, 620,
			"CONTROLS\n\nUI Left/Right/Up/Down: Navigate\nAccept: Confirm / Toggle\nBack: Return to WinDOZ\n\nAndroid: Tap items or press Back", 26);
		controlsText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 26, 0xFFFFFFFF, LEFT, FlxTextBorderStyle.OUTLINE, 0xFF000000);
		controlsText.borderSize = 2;
		controlsText.scrollFactor.set(0, 0);
		controlsText.visible = false;
		controlsText.cameras = [camMenu];
		add(controlsText);

		offsetsText = new FlxText(buttonPosX, 140, 620,
			"LAG ADJUSTMENT\n\nNote Offset: " + Std.string(ClientPrefs.data.noteOffset) + " ms\nRating Offset: " + Std.string(ClientPrefs.data.ratingOffset) + " ms\n\nTap or press Back to return", 26);
		offsetsText.setFormat(Paths.font('AtariST8x16SystemFont.ttf'), 26, 0xFFFFFFFF, LEFT, FlxTextBorderStyle.OUTLINE, 0xFF000000);
		offsetsText.borderSize = 2;
		offsetsText.scrollFactor.set(0, 0);
		offsetsText.visible = false;
		offsetsText.cameras = [camMenu];
		add(offsetsText);
	}

	function setPage(page:String):Void
	{
		curPage = page;
		curAnim = '';
		prefScrollY = 0;
		prefSelected = 0;

		var isOptions = (page == 'options');
		var isPrefs = (page == 'preferences');
		var isControls = (page == 'controls');
		var isOffsets = (page == 'offsets');

		for (i in 0...optionLabels.length)
		{
			if (optionLabels[i] != null)
			{
				optionLabels[i].visible = isOptions && optionNames[i] != "EXIT";
			}
		}

		for (item in prefItems)
		{
			if (item != null) item.visible = isPrefs;
		}
		if (prefDescText != null) prefDescText.visible = isPrefs;
		if (controlsText != null) controlsText.visible = isControls;
		if (offsetsText != null) offsetsText.visible = isOffsets;

		if (!isOptions) closeBrowser();
	}

	function openBrowser(appIndex:Int):Void
	{
		if (browser == null || browserText == null) return;
		if (appIndex == 0 || appIndex == 7)
		{
			playSoundSafe('chartingSounds/keyboard' + FlxG.random.int(1, 3));
			return;
		}

		browserOpenForApp = appIndex;
		browser.visible = true;
		if (browser.animation.getByName(appIndex == 6 ? 'incognito' : 'normal') != null)
			browser.animation.play(appIndex == 6 ? 'incognito' : 'normal');
		if (browserIcon != null) browserIcon.visible = browser.visible;
		browserText.visible = browser.visible;
		browserText.color = appIndex == 6 ? 0xFFFFFFFF : 0xFF3c4f7f;
		playSoundSafe('chartingSounds/openWindow');

		tweenBrowser();

		if (appIndex == 6)
		{
			playDozircAnim('anims/oops', false, false, true);
			RetroAchievements.grantAc('misc-incognito', true, true);
		}
		else if (appIndex != 6 && dozircCurAnimName == 'anims/oops')
		{
			playDozircAnim('anims/default', false, false, true);
		}

		if (appURLs.exists(appIndex))
		{
			browserText.text = appURLs.get(appIndex);
		}
		else
		{
			browserText.text = "youtube.com/@super_eric";
		}

		resetIdleTimer();
	}

	function closeBrowser():Void
	{
		if (browserOpenForApp == -1) return;

		if (browserOpenForApp == 6)
		{
			if (incognitoCloseTimer != null) incognitoCloseTimer.cancel();
			incognitoCloseTimer = new FlxTimer().start(0.3, function(tmr:FlxTimer) {
				if (dozirc == null) return;
				if (dozircCurAnimName != 'anims/oops') return;
				if (browser != null && browser.visible) return;
				playDozircAnim('anims/default', false, false, true);
			});
		}

		if (browserOpenForApp >= 0 && browserOpenForApp < taskBarApps.length)
		{
			var app = taskBarApps[browserOpenForApp];
			if (app != null && app.animation.getByName('idle') != null)
				app.animation.play('idle', false);
		}

		browserOpenForApp = -1;
		playSoundSafe('chartingSounds/exitWindow');
		if (browser != null)
		{
			browser.visible = false;
			if (browserIcon != null) browserIcon.visible = browser.visible;
			if (browserText != null) browserText.visible = browser.visible;
		}

		resetIdleTimer();
	}

	function doIntro():Void
	{
		var delay:Float = 1.5;
		var easeType = FlxEase.quadInOut;

		if (introBg != null && !introBg.alive) introBg.revive();
		if (introWindozBg != null && !introWindozBg.alive) introWindozBg.revive();
				if (windozIntroText != null && !windozIntroText.alive) windozIntroText.revive();
	}

	function handleOffsetsPage():Void
	{
		closeBrowser();
		if (controls.BACK)
		{
			setPage('options');
			return;
		}
		if (dozirc != null && curAnim != 'offsets-page')
		{
			if (dozircShadow != null) dozircShadow.alpha = 0;
			if (signText != null) signText.visible = false;
			curAnim = 'offsets-page';
			playDozircAnim('anims/confused', false, false, true);
		}
		if (debugText != null) debugText.text = 'OFFSET PAGE';
	}

	function playMenuAnim(name:String):Void
	{
		if (dozirc == null) return;

		var nameUpper:String = name.toUpperCase();
		var animName:String = 'anims/default';

		switch (nameUpper)
		{
			case 'CONTROLS':
				animName = 'anims/controls';
			case 'LAG ADJUSTMENT':
				animName = 'anims/confused';
			case 'EXIT':
				animName = 'anims/signAlone';
				if (signText != null)
				{
					signText.visible = true;
					signText.text = "BYE";
				}
			case 'CLEAR SAVE DATA':
				animName = 'anims/signAlone';
				if (signText != null)
				{
					signText.visible = true;
					signText.text = "DEL";
				}
		}

		playAnimIfDifferent(animName, true);
	}

	function playPreferencesAnim(itemName:String):Void
	{
		if (dozirc == null || dozircShadow == null) return;
		var nameUpper:String = itemName.toUpperCase();
		var animName:String = 'anims/default';
		var doesTextChangeBop:Bool = true;

		var currentID:String = "";
		for (opt in retroOptions)
		{
			if (opt.name.toUpperCase() == nameUpper)
			{
				currentID = opt.id;
				break;
			}
		}

		if (nameUpper == 'DOWNSCROLL') animName = ClientPrefs.data.downScroll ? 'anims/down' : 'anims/up';
		else if (nameUpper == 'FLASHING LIGHTS' && ClientPrefs.data.flashing) animName = 'anims/glasses';
		else if (nameUpper == 'FPS')
		{
			doesTextChangeBop = false;
			animName = 'anims/signAlone';
			if (signText != null)
			{
				signText.visible = true;
				signText.text = Std.string(ClientPrefs.data.framerate);
			}
		}
		else if (currentID == 'retroLanguage')
		{
			animName = 'anims/signAlone';
			if (signText != null)
			{
				signText.visible = true;
				signText.text = RetroLanguage.t("options.language.signText", "HI");
			}
		}
		else if (currentID == 'retroMechanics') animName = (getModOption("retroMechanics", true) == true) ? 'anims/online' : 'anims/offline';
		else if (currentID == 'retroShaders') animName = (getModOption("retroShaders", true) == true) ? 'anims/glow' : 'anims/low';
		else if (currentID == 'retroShake' && getModOption("retroShake", true) == true) animName = 'anims/shake';
		else if (currentID == 'retroSongLength') animName = (getModOption("retroSongLength", true) == true) ? 'anims/booba' : 'anims/clock';
		else if (currentID == 'retroSuggestive' && getModOption("retroSuggestive", true) == true) animName = 'anims/oops';
		else if (currentID == 'retroModcharts')
		{
			animName = 'anims/signAlone';
			if (signArrows != null)
			{
				signArrows.visible = true;
				if (getModOption("retroModcharts", true) == true)
				{
					if (signArrows.animation.getByName("shake") != null) signArrows.animation.play("shake");
				}
				else if (signArrows.animation.getByName("idle") != null) signArrows.animation.play("idle");
			}
		}
		else if (currentID == 'retroNotesTransform')
		{
			animName = 'anims/signAlone';
			if (signArrows != null)
			{
				signArrows.visible = true;
				if (getModOption("retroNotesTransform", false) == true)
				{
					if (signArrows.animation.getByName("hazard-off") != null) signArrows.animation.play("hazard-off");
				}
				else if (signArrows.animation.getByName("hazard") != null) signArrows.animation.play("hazard");
			}
		}

		playAnimIfDifferent(animName, doesTextChangeBop);
		if (dozircShake)
		{
			dozircShakeIntensity = ClientPrefs.data.flashing ? 0.005 : 0.0012;
		}
	}

	function playAnimIfDifferent(animName:String, doesTextChangeBop:Bool = true):Void
	{
		if (dozirc == null || signText == null) return;

		if (animName != curAnim || signText.text != curText)
		{
			resetIdleTimer();
			if (dozircShake)
			{
				dozircShake = false;
			}
			dozirc.x = dozircX;
			if (dozircShadow != null) dozircShadow.alpha = 0;
			if (signText != null) signText.visible = false;
			if (doesTextChangeBop == true) tweenDozirc();
			curAnim = animName;
			curText = signText.text;
			playDozircAnim(animName, false, false, true);

			var defaultOffsetX:Float = 83;
			switch (animName)
			{
				case 'anims/default':
					if (signArrows != null) signArrows.visible = false;
				case 'anims/pause':
					dozirc.x = dozircX + defaultOffsetX + 9;
				case 'anims/cpu':
					dozirc.x = dozircX + defaultOffsetX + 50;
				case 'anims/gpu':
					dozirc.x = dozircX + defaultOffsetX + 74;
				case 'anims/glow':
					dozirc.x = dozircX + defaultOffsetX + 207;
				case 'anims/shake':
					dozircShake = true;
			}
		}
	}

	function playDozircAnim(animName:String, force:Bool = false, reverse:Bool = false, loop:Bool = false):Void
	{
		if (dozirc == null) return;
		dozircCurAnimName = animName;
		if (dozirc.anim != null)
		{
			dozirc.anim.play(animName, force, reverse, loop);
		}
	}

	function tweenDozirc():Void
	{
		if (dozirc == null || dozircShadow == null) return;
		cancelTweens();

		var targetY:Float = 10;
		var time:Float = 0.05;
		dozirc.y = dozircY;
		dozircShadow.y = dozircY;
		if (signText != null) signText.y = signTextY;

		var objects:Array<FlxSprite> = [dozirc, dozircShadow, signText, signArrows];
		var ogPositions:Array<Float> = [dozircY, dozircY, signTextY, signArrowsY];
		for (i in 0...objects.length)
		{
			var obj = objects[i];
			if (obj == null) continue;
			var baseY = ogPositions[i];
			dozircTweens.push(
				FlxTween.tween(obj, {y: baseY + targetY}, time, {
					ease: FlxEase.quartOut,
					onComplete: function(_:FlxTween) {
						dozircTweens.push(
							FlxTween.tween(obj, {y: baseY}, time, {
								ease: FlxEase.quadOut
							})
						);
					}
				})
			);
		}
	}

	function tweenBrowser():Void
	{
		if (browser == null) return;
		cancelTweens();

		var targetY:Float = 3;
		var time:Float = 0.03;
		browser.y -= targetY;
		var objects:Array<FlxSprite> = [browser, browserIcon, browserText];
		var ogPositions:Array<Float> = [browserY, browserIconY, browserTextY];
		for (i in 0...objects.length)
		{
			var obj = objects[i];
			if (obj == null) continue;
			var baseY = ogPositions[i];
			browserTweens.push(
				FlxTween.tween(obj, {y: baseY + targetY}, time, {
					ease: FlxEase.quartOut,
					onComplete: function(_:FlxTween) {
						browserTweens.push(
							FlxTween.tween(obj, {y: baseY}, time, {
								ease: FlxEase.quadOut
							})
						);
					}
				})
			);
		}
	}

	function cancelTweens():Void
	{
		for (tween in dozircTweens)
		{
			if (tween != null) tween.cancel();
		}
		dozircTweens = new Array<FlxTween>();
		for (tween in browserTweens)
		{
			if (tween != null) tween.cancel();
		}
		browserTweens = new Array<FlxTween>();
	}

	function resetIdleTimer():Void
	{
		if (idleTimer != null) idleTimer.cancel();
		if (sleepStageTimer != null) sleepStageTimer.cancel();

		if (dozircCurAnimName == 'anims/sleepy' || dozircCurAnimName == 'anims/sleeping')
		{
			playDozircAnim('anims/default', true, false, true);
		}

		if (idleTimer != null)
		{
			idleTimer.start(5, function(_:FlxTimer) {
				dozircSleep();
			});
		}
	}

	function dozircSleep():Void
	{
		if (curAnim != 'anims/default' || !canSleep || browserOpenForApp == 6)
		{
			resetIdleTimer();
			return;
		}

		switch (dozircCurAnimName)
		{
			case 'anims/sleepy':
				playDozircAnim('anims/sleeping', true, false, true);
			default:
				playDozircAnim('anims/sleepy', true, false, true);
				if (sleepStageTimer != null)
				{
					sleepStageTimer.start(3, function(_:FlxTimer) {
						dozircSleep();
					});
				}
		}
	}

	function loadDebugElements():Void
	{
		if (debugText != null) return;

		debugText = new FlxText(0, 0, 0, '', 30);
		debugText.setFormat(Paths.font('vcr.ttf'), 30, 0xFFFFFFFF, CENTER, FlxTextBorderStyle.OUTLINE, 0xFF000000);
		debugText.borderSize = 3;
		debugText.fieldWidth = FlxG.width;
		debugText.screenCenter(X);
		debugText.y = 670;
		debugText.scrollFactor.set(0, 0);
		debugText.visible = true;
		debugText.cameras = [camMenu];
	}

	function initRetroOptions():Void
	{
		var langVal:Dynamic = getModOption("retroLanguage", "en_US");
		RetroLanguage.updateLanguage(langVal != null ? Std.string(langVal) : "en_US");
		retroOptions = [
			{
				name: "Vs. RetroSpecter",
				description: RetroLanguage.t("options.mod_desc"),
				id: "retroPrefsTitle",
				type: OptionType.ENUM,
				enumValues: [" " => null],
				defaultEnumKey: " "
			},
			{
				id: "retroLanguage",
				type: OptionType.ENUM,
				name: RetroLanguage.t("options.language"),
				description: RetroLanguage.t("options.language.desc"),
				enumValues: [
					"en_US" => "en_US",
					"pt_BR" => "pt_BR",
					"es_ES" => "es_ES",
					"it_IT" => "it_IT",
				],
				defaultValue: getModOption("retroLanguage", "en_US"),
				defaultEnumKey: Std.string(getModOption("retroLanguage", "en_US"))
			},
			{
				id: "retroModcharts",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.modcharts"),
				description: RetroLanguage.t("options.modcharts.desc"),
			},
			{
				id: "retroMechanics",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.mechanics"),
				description: RetroLanguage.t("options.mechanics.desc"),
			},
			{
				id: "retroShaders",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.shaders"),
				description: RetroLanguage.t("options.shaders.desc"),
			},
			{
				id: "retroShake",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.shake"),
				description: RetroLanguage.t("options.shake.desc"),
			},
			{
				id: "retroSongLength",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.song_timer"),
				description: RetroLanguage.t("options.song_timer.desc"),
			},
			{
				id: "retroSuggestive",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.suggestive"),
				description: RetroLanguage.t("options.suggestive.desc"),
			},
			{
				id: "retroComboOffY",
				type: OptionType.NUMBER,
				defaultValue: 0,
				min: -50,
				max: 600,
				step: 5,
				precision: 2,
				name: RetroLanguage.t("options.combooffsety"),
				description: RetroLanguage.t("options.combooffsety.desc"),
			},
			{
				id: "retroComboOffX",
				type: OptionType.NUMBER,
				defaultValue: 0,
				min: -700,
				max: 700,
				step: 5,
				precision: 2,
				name: RetroLanguage.t("options.combooffsetx"),
				description: RetroLanguage.t("options.combooffsetx.desc"),
			},
			{
				id: "retroCustomMenus",
				type: OptionType.CHECKBOX,
				defaultValue: true,
				name: RetroLanguage.t("options.custom_menus"),
				description: RetroLanguage.t("options.custom_menus.desc"),
			}
		];
	}

	function ensureModOptionsMap():Map<String, Dynamic>
	{
		if (FlxG.save.data.retroModOptions == null)
		{
			FlxG.save.data.retroModOptions = new Map<String, Dynamic>();
		}
		return cast FlxG.save.data.retroModOptions;
	}

	function getModOption(key:String, defaultValue:Dynamic):Dynamic
	{
		var map = ensureModOptionsMap();
		return map.exists(key) ? map.get(key) : defaultValue;
	}

	function setModOption(key:String, value:Dynamic):Void
	{
		var map = ensureModOptionsMap();
		map.set(key, value);
		FlxG.save.flush();
	}

	function playSoundSafe(key:String, volume:Float = 1.0):Void
	{
		var sound = Paths.sound(key);
		if (sound != null)
		{
			FlxG.sound.play(sound, volume);
		}
	}

	override public function destroy():Void
	{
		cancelTweens();
		if (frontBgTween != null) frontBgTween.cancel();
		if (idleTimer != null) idleTimer.cancel();
		if (sleepStageTimer != null) sleepStageTimer.cancel();
		if (shutdownTimer != null) shutdownTimer.cancel();
		if (incognitoCloseTimer != null) incognitoCloseTimer.cancel();
		if (lastMousePos != null) lastMousePos.put();
		super.destroy();
	}
}
