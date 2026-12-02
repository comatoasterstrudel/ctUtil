package ctUtil.menu;
/**
 * Class for managing menus easily, with reusable and flexible code.
 */
class CtMenuManager
{
	/**
	 * The list of menuOptions this menu has
	 */
	public var menuOptions:Array<Array<CtMenuOption>>;
    
	/**
	 * The function used to check when to increase the selected value.
	 */
    var increaseFunction:Void->Bool;
    
	/**
	 * The function used to check when to increase the selected value.
	 */
    var decreaseFunction:Void->Bool;
    
	/**
	 * The function used to check when to select the currently selected option
	 */
    var selectFunction:Void->Bool;
    
	/**
	 * OPTIONAL; The function used to check when to cancel the currently selected option
	 */
    var cancelFunction:Void->Bool;
	
	/**
	 * OPTIONAL; The function used to increase the selected rack
	 */
	var increaseRackFunction:Void->Bool;

	/**
	 * OPTIONAL; The function used to decrease the selected rack
	 */
	var decreaseRackFunction:Void->Bool;
    
	/**
	 * Is this menu currently enabled?
	 */
    public var enabled:Bool = false;
    
	/**
	 * Which rack is currently selected
	 */
	public var curRack:Int = 0;
    
	/**
	 * Which option is currently selected
	 */
	public var curSelected:Int = 0;
    
	var lastRack:Int = 0;

	var lastSelected:Int = 0;
	
	/**
	 * The cursor sprite for this menu. If this is null, the cursor simply wont be used.
	 */
    public var cursor:CtSprite;
    
	/**
	 * How far the cursor will be spaced from the option its tied to.
	 */
    var cursorSpacing:Float;
    
	/**
	 * Should the cursor use the build in lerping in CtSprite?
	 */
    var cursorDoLerp:Bool;

	/**
	 * Should the cursor update its position every frame?
	 */
	var cursorUpdateEveryFrame:Bool;
    
	/**
	 * DEFAULT: The function used to check when to increase the selected value.
	 */
    public static var defaultIncreaseFunction:Void->Bool;
    
	/**
	 * DEFAULT: The function used to check when to increase the selected value.
	 */
    public static var defaultDecreaseFunction:Void->Bool;
    
	/**
	 * DEFAULT: The function used to check when to select the currently selected option
	 */
    public static var defaultSelectFunction:Void->Bool;
    
	/**
	 * DEFAULT: OPTIONAL; The function used to check when to cancel the currently selected option
	 */
    public static var defaultCancelFunction:Void->Bool;
	
	/**
	 * DEFAULT: OPTIONAL; The function used to increase the selected rack
	 */
	public static var defaultIncreaseRackFunction:Void->Bool;

	/**
	 * OPTIONAL; The function used to decrease the selected rack
	 */
	public static var defaultDecreaseRackFunction:Void->Bool;

	public static var allowOverlappingUISounds:Bool = false;
	
	public var disableLooping:Bool = false;

	public var disableRackLooping:Bool = false;

	/**
	 * Call this to initialize the menu or change the options it has.
	 * @param menuOptions The list of menuOptions this menu has
	 * @param increaseFunction The function used to check when to increase the selected value.
	 * @param decreaseFunction The function used to check when to increase the selected value.
	 * @param selectFunction The function used to check when to select the currently selected option
	 * @param cancelFunction The function used to check when to cancel the currently selected option
	 * @param increaseRackFunction OPTIONAL; The function used to increase the selected rack
	 * @param decreaseRackFunction OPTIONAL; The function used to decrease the selected rack
	 */
	public function new(?increaseFunction:Void->Bool, ?decreaseFunction:Void->Bool, ?selectFunction:Void->Bool, ?cancelFunction:Void->Bool, ?increaseRackFunction:Void->Bool, ?decreaseRackFunction:Void->Bool)
	{        
		if(increaseFunction == null && defaultIncreaseFunction != null) increaseFunction = defaultIncreaseFunction;
		if(decreaseFunction == null && defaultDecreaseFunction != null) decreaseFunction = defaultDecreaseFunction;
		if(selectFunction == null && defaultSelectFunction != null) selectFunction = defaultSelectFunction;
		if(cancelFunction == null && defaultCancelFunction != null) cancelFunction = defaultCancelFunction;
		if(increaseRackFunction == null && defaultIncreaseRackFunction != null) increaseRackFunction = defaultIncreaseRackFunction;
		if(decreaseRackFunction == null && defaultDecreaseRackFunction != null) decreaseRackFunction = defaultDecreaseRackFunction;

        this.increaseFunction = increaseFunction;
        this.decreaseFunction = decreaseFunction;
		this.selectFunction = selectFunction;        
		this.cancelFunction = cancelFunction;
		this.increaseRackFunction = increaseRackFunction;
		this.decreaseRackFunction = decreaseRackFunction;

		resetSelected();
    }
    
	/**
	 * Call this every frame
	 */
    public function update():Void{
        if(!enabled) return;
        
		var doRackIncrease:Bool = increaseRackFunction != null ? increaseRackFunction() : false;
		var doRackDecrease:Bool = decreaseRackFunction != null ? decreaseRackFunction() : false;

		if (doRackIncrease && !doRackDecrease)
		{
			changeRack(1);
		}
		else if (!doRackIncrease && doRackDecrease)
		{
			changeRack(-1);
		}
        
        var doIncrease:Bool = increaseFunction != null ? increaseFunction() : false;
        var doDecrease:Bool = decreaseFunction != null ? decreaseFunction() : false;
        
        if(doIncrease && !doDecrease){
            changeSelection(1);
        } else if(!doIncrease && doDecrease){
            changeSelection(-1);
        }
        
		var doSelection:Bool = selectFunction != null ? selectFunction() : false;

        if(doSelection) makeSelection();    
		
		var doCancel:Bool = cancelFunction != null ? cancelFunction() : false;

		if(doCancel) cancelSelection(); 
		
		if(cursorUpdateEveryFrame && cursor.alive){
			updateCursorWithOption(menuOptions[curRack][curSelected]);
		}
    }
    
	/**
	 * Call this to change which rack is selected!!
	 * @param amount How many selections to move
	 */
	public function changeRack(amount:Int = 0):Void
	{
		curRack += amount;

		if (curRack >= menuOptions.length)
		{
			if(disableRackLooping) curRack = menuOptions.length - 1; else curRack = 0;
		}
		else if (curRack < 0)
		{
			if(disableRackLooping) curRack = 0; else curRack = menuOptions.length - 1;
		}

		if(curRack != lastRack && amount != 0){
			if(getUiSound("scrollRack") != "" && playScrollRackSound){
				playUISound(getUiSound("scrollRack"));
			}	
		}

		lastRack = curRack;

		changeSelection();
	}
    
	/**
	 * Call this to change which menu option is selected!!
	 * @param amount How many selections to move
	 */
	public function changeSelection(amount:Int = 0):Void
	{
        curSelected += amount;
        
		if (curSelected >= menuOptions[curRack].length)
		{
            if(disableLooping) curSelected = menuOptions[curRack].length - 1; else curSelected = 0;
        } else if(curSelected < 0){
			if(disableLooping) curSelected = curSelected = 0; else curSelected = menuOptions[curRack].length - 1;
        }

		if(curSelected != lastSelected && amount != 0){
			if(getUiSound("scrollSelected") != "" && playScrollSelectedSound){
				playUISound(getUiSound("scrollSelected"));
			}	
		}

		lastSelected = curSelected;

		for (rack in 0...menuOptions.length)
		{			
			for (i in 0...menuOptions[curRack].length)
			{
				var option = menuOptions[rack][i];
                
				if(option == null) continue;
				
				if ((curRack != rack || curSelected != i) && option.nonHoverFunction != null)
				{
					option.nonHoverFunction(option.sprite);
				}
				else if (curRack == rack && curSelected == i)
				{
					if (option.hoverFunction != null)
						option.hoverFunction(option.sprite);

					updateCursorWithOption(option);
				}
			}
		}
	}

	/**
	 * Call this when the player presses the accept button
	 */
    function makeSelection():Void{
		var option = menuOptions[curRack][curSelected];
        
        if(option.clickFunction != null) {
			option.clickFunction(option.sprite);

			if(getUiSound("select") != "" && playSelectSound){
				playUISound(getUiSound("select"));
			}	
		}
    }
	
	function cancelSelection():Void{
    	var option = menuOptions[curRack][curSelected];
        
        if(option.cancelFunction != null) {
			option.cancelFunction(option.sprite);

			if(getUiSound("cancel") != "" && playCancelSound){
				playUISound(getUiSound("cancel"));
			}	
		}
	}
	
	/**
	 * Call this to set the options for this menu.
	 * @param menuOptions Which options the menu should have.
	 * @param reset Should this menu reset the currently selected option to 0?
	 */
	public function setMenuOptions(menuOptions:Array<Array<CtMenuOption>>, ?reset:Bool = false):Void
	{		
		menuOptions = menuOptions.filter(function(subArray) {
			return subArray.length > 0;
		});

		if(!checkOptionsValidity(menuOptions)) return;

		this.menuOptions = menuOptions;
		
		if (reset)
			resetSelected();
		if (enabled)
		{
			changeRack();
		}
	}

	/**
	 * Call this to enable this menu
	 * @param reset Should this menu reset the currently selected option to 0?
	 */
    public function enable(?reset:Bool = false):Void{
		if (!checkOptionsValidity(menuOptions))
		{
			FlxG.log.error("Can't enable menu without options!! Run setMenuOptions() first!");
			enabled = false;
			return;
		}
        enabled = true;
        if(cursor != null) cursor.revive();
		if (reset)
			resetSelected();
		changeRack();
    }
    
	/**
	 * Call this to disable this menu
	 * @param reset Should this menu reset the currently selected option to 0?
	 */
    public function disable(?reset:Bool = false):Void{
        enabled = false;
        if(cursor != null) cursor.kill();
		if (reset)
			resetSelected();
	}

	function checkOptionsValidity(options:Array<Array<CtMenuOption>>):Bool{
		if(options.length <= 0) return false;

		for(rack in options){
			if(rack.length <= 0) return false;
		}

		return true;	
	}

	/**
	 * Call this to reset the currently selected option and rack
	 */
	function resetSelected():Void
	{
		curRack = 0;
		curSelected = 0;
    }
    
	/**
	 * Call this to add a cursor to this menu
	 * @param cursor The CtSprite you want to use as a cursor
	 * @param cursorSpacing How far the cursor will be spaced from the option its tied to. 
	 * @param cursorDoLerp Should the cursor use the build in lerping in CtSprite?
	 * @return The cursor used
	 */
    public function addCursor(cursor:CtSprite, cursorSpacing:Float, ?cursorDoLerp:Bool = false, ?cursorUpdateEveryFrame:Bool = false):FlxSprite{
        this.cursor = cursor;
        this.cursorSpacing = cursorSpacing;
        this.cursorDoLerp = cursorDoLerp;
		this.cursorUpdateEveryFrame = cursorUpdateEveryFrame;

		if (cursorDoLerp)
		{
			cursor.lerpManager.lerpX = true;
			cursor.lerpManager.lerpY = true;
		}
		if (enabled)
		{
			cursor.revive();
			changeSelection();
		}
		else
		{
			cursor.kill();
		}
        return cursor;
    }
	/**
	 * Call this to move the cursor to an option, if the cursor isn't null
	 * @param option The option the cursor should move to
	 */
	public function updateCursorWithOption(option:CtMenuOption):Void
	{
		if (cursor != null && option.cursorDirection != null)
		{
			cursor.revive();
			var pos = new FlxPoint();
			switch (option.cursorDirection)
			{
				case LEFT:
					pos.set(option.sprite.x - cursor.width - cursorSpacing, option.sprite.y + option.sprite.height / 2 - cursor.height / 2);
					cursor.angle = 270;
				case RIGHT:
					pos.set(option.sprite.x + option.sprite.width + cursorSpacing, option.sprite.y + option.sprite.height / 2 - cursor.height / 2);
					cursor.angle = 90;
				case DOWN:
					pos.set(option.sprite.x + option.sprite.width / 2 - cursor.width / 2, option.sprite.y + option.sprite.height + cursorSpacing);
					cursor.angle = 180;
				case UP:
					pos.set(option.sprite.x + option.sprite.width / 2 - cursor.width / 2, option.sprite.y - cursor.height - cursorSpacing);
					cursor.angle = 0;
			}
			if (cursorDoLerp)
			{
				cursor.lerpManager.targetPosition.set(pos.x, pos.y);
			}
			else
			{
				cursor.setPosition(pos.x, pos.y);
			}
		}
		else if (cursor != null && option.cursorDirection == null)
		{
			cursor.kill();
			FlxG.log.error("Menu option has no cursor direction listed. Cursor will be killed.");
		}
	}

	public static function setDefaultControls(?increaseFunction:Void->Bool, ?decreaseFunction:Void->Bool, ?selectFunction:Void->Bool, ?cancelFunction:Void->Bool, ?increaseRackFunction:Void->Bool, ?decreaseRackFunction:Void->Bool)
	{        
		if(increaseFunction != null) defaultIncreaseFunction = increaseFunction;
		if(decreaseFunction != null) defaultDecreaseFunction = decreaseFunction;
		if(selectFunction != null) defaultSelectFunction = selectFunction;
		if(cancelFunction != null) defaultCancelFunction = cancelFunction;
		if(increaseRackFunction != null) defaultIncreaseRackFunction = increaseRackFunction;
		if(decreaseRackFunction != null) defaultDecreaseRackFunction = decreaseRackFunction;
	}

	public static var uiSound:FlxSound;

	public static var defaultSelectSoundPath:String = "";
	public static var defaultScrollSelectedSoundPath:String = "";
	public static var defaultScrollRackSoundPath:String = "";
	public static var defaultCancelSoundPath:String = "";

	public var selectSoundPath:String = "";
	public var scrollSelectedSoundPath:String = "";
	public var scrollRackSoundPath:String = "";
	public var cancelSoundPath:String = "";

	public var playSelectSound:Bool = true;
	public var playScrollSelectedSound:Bool = true;
	public var playScrollRackSound:Bool = true;
	public var playCancelSound:Bool = true;

	public static function playUISound(path:String):Void{
		if(allowOverlappingUISounds){
			CtSound.play(path);
		} else {
			if(uiSound != null){
			uiSound.stop();
			uiSound.destroy();
			uiSound = null;
		}

			uiSound = CtSound.play(path);
		}
	}

	/**
	 * types:
	 * 
	 * select
	 * scrollSelected
	 * scrollRack
	 * cancel
	 */
	function getUiSound(type:String):String{
		var thingBase:String = "";
		var thingDefault:String = "";

		switch(type){
			case "select":
				thingBase = selectSoundPath;
				thingDefault = defaultSelectSoundPath;
			case "scrollSelected":
				thingBase = scrollSelectedSoundPath;
				thingDefault = defaultScrollSelectedSoundPath;
			case "scrollRack":
				thingBase = scrollRackSoundPath;
				thingDefault = defaultScrollRackSoundPath;
			case "cancel":
				thingBase = cancelSoundPath;
				thingDefault = defaultCancelSoundPath;
		}

		if(thingBase == "" && thingDefault != ""){
			return thingDefault;
		} else if(thingBase != ""){
			return thingBase;
		} else {
			return "";
		}
	}
}