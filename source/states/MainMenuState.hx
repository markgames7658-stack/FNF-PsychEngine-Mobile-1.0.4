package states;

import backend.WeekData;
import flixel.addons.transition.FlxTransitionableState;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import options.OptionsState;

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '1.0.4';
	public static var curSelected:Int = 0;

	var menuItems:FlxTypedGroup<FlxSprite>;

	var currentPage:Int = 0;
	var selectedSomething:Bool = false;

	var camMain:FlxCamera;
	var camExtras:FlxCamera;

	var mainItems:Array<String> = new Array<String>();
	var extraItems:Array<String> = new Array<String>();
	var mainLocked:Array<Bool> = new Array<Bool>();
	var extraLocked:Array<Bool> = new Array<Bool>();

	override function create()
	{
		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		#end
		Mods.loadTopMod();

		mainItems.push('story');
		mainItems.push('firstfreeplay');
		mainItems.push('extras');
		mainItems.push('options');

		extraItems.push('trophies');
		extraItems.push('side');
		extraItems.push('credits');
		extraItems.push('gallerylocked');

		mainLocked.push(false);
		mainLocked.push(true);
		mainLocked.push(false);
		mainLocked.push(false);

		extraLocked.push(false);
		extraLocked.push(false);
		extraLocked.push(false);
		extraLocked.push(true);

		persistentUpdate = true;
		persistentDraw = true;

		super.create();

		var bg = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		camMain = new FlxCamera();
		camExtras = new FlxCamera();
		camMain.bgColor.alpha = 0;
		camExtras.bgColor.alpha = 0;

		FlxG.cameras.add(camMain, false);
		FlxG.cameras.add(camExtras, false);

		camExtras.visible = false;

		menuItems = new FlxTypedGroup<FlxSprite>();
		add(menuItems);

		#if !mobile
		FlxG.mouse.visible = true;
		#end

		createPage();

		if (FlxG.sound.music == null)
			FlxG.sound.playMusic(Paths.music('freakyMenu'), 0.7);
	}

	function createPage()
	{
		while (menuItems.members.length > 0)
		{
			var oldItem = menuItems.members.shift();
			menuItems.remove(oldItem, true);
			if (oldItem != null)
				oldItem.destroy();
		}

		var names = currentPage == 0 ? mainItems : extraItems;
		var count:Int = names.length;
		var spacing:Float = 30;
		var createdItems:Array<FlxSprite> = new Array<FlxSprite>();
		var totalWidth:Float = 0;

		for (i in 0...count)
		{
			var name = names.slice(i, i + 1).shift();

			var item = new FlxSprite();
			item.frames = Paths.getSparrowAtlas('menus/mainmenu/' + name);
			item.animation.addByPrefix('bright', 'BRIGHT', 24, true);
			item.animation.addByPrefix('dark', 'DARK', 24, true);
			item.animation.play('dark');

			item.antialiasing = ClientPrefs.data.antialiasing;
			item.updateHitbox();

			if (item.width > 280)
			{
				var scaleRatio:Float = 280 / item.width;
				item.scale.set(scaleRatio, scaleRatio);
				item.updateHitbox();
			}

			item.ID = i;
			item.cameras = [currentPage == 0 ? camMain : camExtras];
			createdItems.push(item);
			totalWidth += item.width;
		}

		if (count > 1)
			totalWidth += spacing * (count - 1);

		var currentX:Float = (FlxG.width - totalWidth) / 2;
		if (currentX < 20) currentX = 20;

		for (item in createdItems)
		{
			item.x = currentX;
			item.y = (FlxG.height - item.height) / 2;
			currentX += item.width + spacing;
			menuItems.add(item);
		}

		curSelected = 0;
		changeSelection();
	}

	function changeSelection(change:Int = 0)
	{
		var names = currentPage == 0 ? mainItems : extraItems;
		curSelected = FlxMath.wrap(curSelected + change, 0, names.length - 1);

		FlxG.sound.play(Paths.sound('scrollMenu'));

		for (item in menuItems.members)
		{
			if (item != null)
			{
				if (item.ID == curSelected)
					item.animation.play('bright');
				else
					item.animation.play('dark');
			}
		}
	}

	function changePage(page:Int)
	{
		if (currentPage == page)
			return;

		currentPage = page;
		camMain.visible = (currentPage == 0);
		camExtras.visible = (currentPage == 1);

		createPage();
	}

	function cleanupCameras()
	{
		if (camMain != null)
		{
			FlxG.cameras.remove(camMain, true);
			camMain = null;
		}
		if (camExtras != null)
		{
			FlxG.cameras.remove(camExtras, true);
			camExtras = null;
		}
	}

	function selectItem()
	{
		var names = currentPage == 0 ? mainItems : extraItems;
		var locked = currentPage == 0 ? mainLocked : extraLocked;
		var name = names.slice(curSelected, curSelected + 1).shift();
		var isLocked = locked.slice(curSelected, curSelected + 1).shift();

		if (isLocked)
		{
			FlxG.sound.play(Paths.sound('cancelMenu'));
			return;
		}

		if (name == 'extras')
		{
			FlxG.sound.play(Paths.sound('confirmMenu'));
			changePage(1);
			return;
		}

		selectedSomething = true;
		FlxG.sound.play(Paths.sound('confirmMenu'));

		var selected:FlxSprite = null;
		for (item in menuItems.members)
		{
			if (item != null && item.ID == curSelected)
			{
				selected = item;
				break;
			}
		}

		FlxFlicker.flicker(
			selected,
			1,
			0.06,
			false,
			false,
			function(_)
			{
				cleanupCameras();

				switch (name)
				{
					case 'story':
						WeekData.reloadWeekFiles(true);
						MusicBeatState.switchState(new StoryMenuState());

					case 'side':
						WeekData.reloadWeekFiles(false);
						MusicBeatState.switchState(new FreeplayState());

					case 'options':
						OptionsState.onPlayState = false;
						MusicBeatState.switchState(new OptionsState());

					case 'credits':
						MusicBeatState.switchState(new CreditsState());

					#if ACHIEVEMENTS_ALLOWED
					case 'trophies':
						MusicBeatState.switchState(new AchievementsMenuState());
					#end

					default:
						selectedSomething = false;
				}
			}
		);
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (selectedSomething)
			return;

		if (controls.UI_LEFT_P)
			changeSelection(-1);

		if (controls.UI_RIGHT_P)
			changeSelection(1);

		var backPressed:Bool = controls.BACK;
		#if android
		if (FlxG.android.justReleased.BACK)
			backPressed = true;
		#end

		if (backPressed)
		{
			if (currentPage == 1)
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));
				changePage(0);
			}
			else
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));
				cleanupCameras();
				FlxTransitionableState.skipNextTransIn = true;
				FlxTransitionableState.skipNextTransOut = true;
				MusicBeatState.switchState(new TitleState());
			}
			return;
		}

		if (controls.ACCEPT)
		{
			selectItem();
			return;
		}

		var activeCam:FlxCamera = (currentPage == 0 ? camMain : camExtras);

		#if mobile
		for (touch in FlxG.touches.justStarted())
		{
			for (item in menuItems.members)
			{
				if (item != null && touch.overlaps(item, activeCam))
				{
					if (curSelected != item.ID)
					{
						curSelected = item.ID;
						changeSelection();
					}
					else
					{
						selectItem();
					}
					return;
				}
			}
		}
		#else
		if (FlxG.mouse.justPressed)
		{
			for (item in menuItems.members)
			{
				if (item != null && FlxG.mouse.overlaps(item, activeCam))
				{
					if (curSelected != item.ID)
					{
						curSelected = item.ID;
						changeSelection();
					}
					else
					{
						selectItem();
					}
					break;
				}
			}
		}
		#end
	}

	override function destroy()
	{
		cleanupCameras();
		super.destroy();
	}
}
