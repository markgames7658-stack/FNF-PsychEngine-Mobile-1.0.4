package states;

import flixel.addons.transition.FlxTransitionableState;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxMath;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import options.OptionsState;

class RetroMainMenu extends MusicBeatState
{
	var menuItems:FlxTypedGroup<FlxSprite>;

	var currentPage:Int = 0;
	var curSelected:Int = 0;
	var selectedSomething:Bool = false;

	var camMain:FlxCamera;
	var camExtras:FlxCamera;

	var mainItems:Array<String> = [
		'story',
		'firstfreeplay',
		'extras',
		'options'
	];

	var extraItems:Array<String> = [
		'trophies',
		'side',
		'credits',
		'gallerylocked'
	];

	var mainLocked:Array<Bool> = [
		false, true, false, false
	];

	var extraLocked:Array<Bool> = [
		false, false, false, true
	];

	override function create()
	{
		super.create();

		persistentUpdate = true;
		persistentDraw = true;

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
			var oldItem = menuItems.members[0];
			menuItems.remove(oldItem, true);
			if (oldItem != null)
				oldItem.destroy();
		}

		var names = currentPage == 0 ? mainItems : extraItems;

		for (i in 0...names.length)
		{
			var name = names[i];

			var item = new FlxSprite();
			item.frames = Paths.getSparrowAtlas('menus/mainmenu/' + name);
			item.animation.addByPrefix('bright', 'BRIGHT', 24, true);
			item.animation.addByPrefix('dark', 'DARK', 24, true);
			item.animation.play('dark');

			item.antialiasing = ClientPrefs.data.antialiasing;
			item.updateHitbox();

			item.x = (FlxG.width - item.width) / 2;
			item.y = FlxG.height * 0.19 + i * 105;
			item.ID = i;

			item.cameras = [currentPage == 0 ? camMain : camExtras];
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
				item.animation.play('dark');
		}

		var selected = menuItems.members[curSelected];
		if (selected != null)
			selected.animation.play('bright');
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

	function selectItem()
	{
		var names = currentPage == 0 ? mainItems : extraItems;
		var locked = currentPage == 0 ? mainLocked : extraLocked;
		var name = names[curSelected];

		if (locked[curSelected])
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

		var selected = menuItems.members[curSelected];

		FlxFlicker.flicker(
			selected,
			1,
			0.06,
			false,
			false,
			function(_)
			{
				switch (name)
				{
					case 'story':
						MusicBeatState.switchState(new StoryMenuState());

					case 'side':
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

		if (controls.UI_UP_P)
			changeSelection(-1);

		if (controls.UI_DOWN_P)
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
		if (camMain != null)
			FlxG.cameras.remove(camMain, true);
		if (camExtras != null)
			FlxG.cameras.remove(camExtras, true);
		super.destroy();
	}
}
