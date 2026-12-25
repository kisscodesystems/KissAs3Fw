/**
 * This class is a part of the KissAs3Fw ActionScript framework.
 * See the header comment lines of the
 * com.kisscodesystems.KissAs3Fw.Application
 * The whole framework is available at:
 * https://github.com/kisscodesystems/KissAs3Fw
 * Demo applications:
 * https://github.com/kisscodesystems/KissAs3Dm
 *
 * DESCRIPTION:
 * Application.
 * The root object of every application built on this framework. Every other object
 * of it holds a reference to this one and reaches everything through it.
 *
 * MAIN FEATURES:
 * - it builds every configuration and every manager of the framework, and the
 *   extenders of it replace any one of those with their own by overriding the
 *   initialize method belonging to it
 * - it is the sink of the tracing: every object of the framework logs into the trace
 *   method of this one, and the tracer displays the collected messages frame by frame
 * - it follows the size of the stage, so every object standing on it can follow that
 * - the three layers of a displayed application are built by the createLayers: the
 *   background, the middleground holding the widgets and the panels, and the
 *   foreground displaying the alerts
 * - the short messages telling about something that has happened stand over all of
 *   those layers, on a layer of their own (see getToastLayer and the ToastManager): it is
 *   kept the topmost child of the stage, over this whole application, the tracer as well,
 *   and over every object put onto the stage later on, a fullscreen picture or video too
 * - it draws every text and every icon of itself over again a moment after it has
 *   reached the stage, see the startupRefresh
 * - a work that takes long is done behind the alert telling that it is being done,
 *   see the runWithLoading
 * - it keeps its own state: that state is saved every time this application is sent to
 *   the background and restored on the first frame of the next start, so an application
 *   killed in the background by the operating system goes on where it has been left, see
 *   the saveState and the restoreState. This one keeps the language and the displaying
 *   style, and every extender adds its own values by overriding collectState and applyState
 * - it knows the environment it is running in from the id of its application descriptor,
 *   so a development, a test and a production build differ in that id only, see the
 *   EnumAppEnvs.appEnvOfAppId
 */

package com.kisscodesystems.KissAs3Fw
{
  import com.kisscodesystems.KissAs3Fw.app.Background;
  import com.kisscodesystems.KissAs3Fw.app.Foreground;
  import com.kisscodesystems.KissAs3Fw.app.Middleground;
  import com.kisscodesystems.KissAs3Fw.app.PanelSettings;
  import com.kisscodesystems.KissAs3Fw.app.Tracer;
  import com.kisscodesystems.KissAs3Fw.base.BaseScroll;
  import com.kisscodesystems.KissAs3Fw.base.BaseSprite;
  import com.kisscodesystems.KissAs3Fw.config.ComponentsConfig;
  import com.kisscodesystems.KissAs3Fw.config.DynamicsConfig;
  import com.kisscodesystems.KissAs3Fw.config.PropertiesConfig;
  import com.kisscodesystems.KissAs3Fw.enum.EnumAppEnvs;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumOkCancel;
  import com.kisscodesystems.KissAs3Fw.enum.EnumTextKeys;
  import com.kisscodesystems.KissAs3Fw.manager.BackgroundManager;
  import com.kisscodesystems.KissAs3Fw.manager.CacheManager;
  import com.kisscodesystems.KissAs3Fw.manager.ContextMenuManager;
  import com.kisscodesystems.KissAs3Fw.manager.DeviceIdManager;
  import com.kisscodesystems.KissAs3Fw.manager.EmojiManager;
  import com.kisscodesystems.KissAs3Fw.manager.FontManager;
  import com.kisscodesystems.KissAs3Fw.manager.IconManager;
  import com.kisscodesystems.KissAs3Fw.manager.LabelManager;
  import com.kisscodesystems.KissAs3Fw.manager.NetConnectionManager;
  import com.kisscodesystems.KissAs3Fw.manager.ServerManager;
  import com.kisscodesystems.KissAs3Fw.manager.SoundManager;
  import com.kisscodesystems.KissAs3Fw.manager.StateManager;
  import com.kisscodesystems.KissAs3Fw.manager.ToastManager;
  import com.kisscodesystems.KissAs3Fw.manager.UrlRequestManager;
  import com.kisscodesystems.KissAs3Fw.manager.WidgetManager;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonLink;
  import com.kisscodesystems.KissAs3Fw.ui.ButtonText;
  import com.kisscodesystems.KissAs3Fw.ui.ContentSingle;
  import com.kisscodesystems.KissAs3Fw.ui.Widget;
  import com.kisscodesystems.KissAs3Fw.user.User;
  import com.kisscodesystems.KissAs3Fw.util.Utils;
  import flash.desktop.NativeApplication;
  import flash.display.DisplayObject;
  import flash.display.DisplayObjectContainer;
  import flash.display.Sprite;
  import flash.display.StageAlign;
  import flash.display.StageScaleMode;
  import flash.events.Event;
  import flash.events.EventDispatcher;
  import flash.events.PermissionEvent;
  import flash.events.TimerEvent;
  import flash.globalization.DateTimeFormatter;
  import flash.media.Camera;
  import flash.filesystem.File;
  import flash.geom.Matrix;
  import flash.media.Microphone;
  import flash.permissions.PermissionStatus;
  import flash.text.TextFormat;
  import flash.utils.Timer;
  public class Application extends BaseSprite
  {
    /**
     * TRACING LEVELS:
     * 0: framework debug
     * 1: framework info
     * 2: spare
     * 3: application debug
     * 4: application info
     * 5: spare
     * 6: any warning (errors in logic of application)
     * 7: any exception (errors in catch codes)
     * 8: spare
     * 9: no logging
     */
    // The environment this application is running in. A production one traces nothing.
    // It is read from the id of the application descriptor before the constructor runs, so
    // even the very first message of the initialization is traced in a development build.
    // An extender may still set it in its own constructor to force one environment.
    protected var appEnv:String = appEnvOfDescriptor();
    // The longest message the tracer displays, the longer ones are shortened to this.
    protected var traceMaxLength:int = 1000;
    // The permission of the camera and of the microphone is a device permission, and it
    // is asked for once only: the answer that has been given stands until this
    // application is started again, so asking a second time would change nothing.
    private var askedForCameraPermission:Boolean = false;
    private var askedForMicrophonePermission:Boolean = false;
    private var askedForFilePermission:Boolean = false;
    // The scroll of the content that has been handed a drag over last: it keeps that drag
    // until the mouse is released, see the scrolling starter below.
    private var scrollingBaseScroll:BaseScroll = null;
    // The press that has been handed over to the scrolling of a content: a press bubbles up
    // from the pressed object through every parent of it, and only the deepest one of them
    // hands it over, see claimPressForScrolling.
    private var scrollingPressEvent:Event = null;
    protected var utils:Utils = null;
    protected var propertiesConfig:PropertiesConfig = null;
    protected var componentsConfig:ComponentsConfig = null;
    protected var dynamicsConfig:DynamicsConfig = null;
    protected var backgroundManager:BackgroundManager = null;
    protected var cacheManager:CacheManager = null;
    protected var contextMenuManager:ContextMenuManager = null;
    protected var deviceIdManager:DeviceIdManager = null;
    protected var stateManager:StateManager = null;
    protected var fontManager:FontManager = null;
    protected var emojiManager:EmojiManager = null;
    protected var iconManager:IconManager = null;
    protected var soundManager:SoundManager = null;
    protected var labelManager:LabelManager = null;
    protected var toastManager:ToastManager = null;
    protected var widgetManager:WidgetManager = null;
    protected var serverManager:ServerManager = null;
    protected var urlRequestManager:UrlRequestManager = null;
    protected var netConnectionManager:NetConnectionManager = null;
    protected var user:User = null;
    // The three layers of the displayed application. They are built by createLayers only,
    // so an application that draws everything on its own never gets any of them.
    protected var background:Background = null;
    protected var middleground:Middleground = null;
    protected var foreground:Foreground = null;
    // The type of the application, it stands in front of the name of it when it is not empty.
    protected var applicationType:String = "";
    // The menu of the application as an xml string, the panel of the menu displays it.
    protected var menuxml:String = "";
    // The number of the messages one single source may display inside one frame. The messages
    // of that source above this number are counted only: see the trace method below.
    private const TRACESPERSOURCE:int = 2;
    // The number of the messages one single frame may display at most, whatever they come from.
    private const MAXTRACESPERFRAME:int = 200;
    // The messages of a sampled source are reported with this in front of them.
    private const SUPPRESSEDMARGIN:String = "   ... ";
    // The font size answered while there is no stage to calculate one of.
    private const FONT_SIZE_WITHOUT_STAGE:int = 20;
    // The master switch of the tracing: when false, no trace reaches the tracer at all.
    private var traceIsEnabled:Boolean = true;
    // The re-entrancy latch of the tracing: true while a trace is being processed.
    // The tracer and its elements are tracing as well, so without this latch the very
    // first trace would recurse endlessly: through the still null tracer while it is
    // being constructed, and later through the textbox and the scroll of the tracer
    // while the message is being appended and scrolled to.
    private var inTrace:Boolean = false;
    private var tracesToDisplay:Array = null;
    private var tracesPerSource:Object = null;
    private var tracesSuppressed:int = 0;
    private var tracer:Tracer = null;
    // The layer of the toast messages (see getToastLayer): the topmost child of the stage,
    // built when the first toast is displayed.
    private var toastLayer:Sprite = null;
    // The lowest level of the messages to be displayed. Set it through setTraceLevel only:
    // that method keeps the master switch of the tracing above in sync with this level.
    private var traceLevel:int = 9;
    private var dateTimeFormatter:DateTimeFormatter = new DateTimeFormatter("en-US");
    // The font size calculated of the size of the stage the last time.
    private var lastCalculatedFontSize:int = 0;
    // The permission managers waiting to be asked and the one being asked at the moment.
    // A machine displays one single permission question at a time, so these two turn the
    // askings of this application into one single row of them: see askPermissionOf below.
    // The permission of the files has no manager of its own, a file asks for it itself, so
    // the row holds the objects asking for a permission: a PermissionManager or a File.
    private var permissionManagersToAsk:Array = new Array();
    private var permissionManagerAsked:EventDispatcher = null;
    // The timer of the drawing of everything over again after the start, and the flag of
    // the single run of it: see the startupRefresh below.
    private var startupRefreshTimer:Timer = null;
    private var startupRefreshDone:Boolean = false;
    // The work that is being done behind the alert telling that something long is going on,
    // the unique string that alert is closed by and the timer of the pause that alert needs
    // to reach the screen: see runWithLoading.
    private var loadingTimer:Timer = null;
    private var loadingWork:Function = null;
    private var loadingUniqueString:String = "";
    // The keys of the values this class keeps in the state of the application. Every
    // extender keeps its own values under keys starting with its own name, so the values
    // of two classes never overwrite each other.
    private const STATE_LANG_CODE:String = "Application.langCode";
    private const STATE_DISPLAYING_STYLE:String = "Application.displayingStyle";
    // The flag of the single restoring of the state, the one of the first frame.
    private var stateRestored:Boolean = false;
    /**
     * Constructs the application: it builds every configuration and every manager of the
     * framework first, and then it asks the extender of this class for the objects of it.
     */
    public function Application():void
    {
      try
      {
        super(this);
        initialize();
        createObjects();
        if (application.isTraced(1)) application.trace("<Application> constructed.", 1);
      }
      catch (e:Error)
      {
        if (isTraced(7)) this.trace("<Application> main error: " + e.getStackTrace(), 7);
      }
    }
    /**
     * Returns the helper methods of the framework.
     */
    public function getUtils():Utils
    {
      return utils;
    }
    /**
     * Returns the properties of this application: the name, the version and the like.
     */
    public function getPropertiesConfig():PropertiesConfig
    {
      return propertiesConfig;
    }
    /**
     * Returns the values every component of the framework is built of.
     */
    public function getComponentsConfig():ComponentsConfig
    {
      return componentsConfig;
    }
    /**
     * Returns the displayed properties of this application, the ones that can be changed.
     */
    public function getDynamicsConfig():DynamicsConfig
    {
      return dynamicsConfig;
    }
    /**
     * Returns the manager of the embedded background images.
     */
    public function getBackgroundManager():BackgroundManager
    {
      return backgroundManager;
    }
    /**
     * Returns the manager of the cached files.
     */
    public function getCacheManager():CacheManager
    {
      return cacheManager;
    }
    /**
     * Returns the manager of the context menu.
     */
    public function getContextMenuManager():ContextMenuManager
    {
      return contextMenuManager;
    }
    /**
     * Returns the manager of the identifier of the device this application is running on.
     */
    public function getDeviceIdManager():DeviceIdManager
    {
      return deviceIdManager;
    }
    /**
     * Returns the manager keeping the state of this application on the device.
     */
    public function getStateManager():StateManager
    {
      return stateManager;
    }
    /**
     * Returns the manager of the embedded fonts.
     */
    public function getFontManager():FontManager
    {
      return fontManager;
    }
    /**
     * Returns the manager of the embedded emojis.
     */
    public function getEmojiManager():EmojiManager
    {
      return emojiManager;
    }
    /**
     * Returns the manager of the embedded icons.
     */
    public function getIconManager():IconManager
    {
      return iconManager;
    }
    /**
     * Returns the manager of the embedded sounds.
     */
    public function getSoundManager():SoundManager
    {
      return soundManager;
    }
    /**
     * Returns the manager of the labels: every displayed text comes from there.
     */
    public function getLabelManager():LabelManager
    {
      return labelManager;
    }
    /**
     * Returns the manager of the toast messages.
     */
    public function getToastManager():ToastManager
    {
      return toastManager;
    }
    /**
     * Returns the manager of the widgets.
     */
    public function getWidgetManager():WidgetManager
    {
      return widgetManager;
    }
    /**
     * Returns the manager of the servers of this application.
     */
    public function getServerManager():ServerManager
    {
      return serverManager;
    }
    /**
     * Returns the manager of the url requests.
     */
    public function getUrlRequestManager():UrlRequestManager
    {
      return urlRequestManager;
    }
    /**
     * Returns the manager of the net connection.
     */
    public function getNetConnectionManager():NetConnectionManager
    {
      return netConnectionManager;
    }
    /**
     * Returns the one using this application.
     */
    public function getUser():User
    {
      return user;
    }
    /**
     * Returns the bottom layer of this application, or null when there is none of it.
     */
    public function getBackground():Background
    {
      return background;
    }
    /**
     * Returns the middle layer of this application, or null when there is none of it.
     */
    public function getMiddleground():Middleground
    {
      return middleground;
    }
    /**
     * Returns the top layer of this application, or null when there is none of it.
     */
    public function getForeground():Foreground
    {
      return foreground;
    }
    /**
     * Returns the environment this application is running in, one of the EnumAppEnvs values.
     */
    public function getAppEnv():String
    {
      return appEnv;
    }
    /**
     * Returns the environment told by the id of the application descriptor of this
     * application. A descriptor that cannot be read means a production application.
     */
    private static function appEnvOfDescriptor():String
    {
      try
      {
        const descriptor:XML = NativeApplication.nativeApplication.applicationDescriptor;
        const ns:Namespace = descriptor.namespace();
        return EnumAppEnvs.appEnvOfAppId(String(descriptor.ns::id));
      }
      catch (e:Error)
      {
        // nothing can be traced here: the tracing itself depends on the environment
      }
      return EnumAppEnvs.appEnvPrd();
    }
    /**
     * Returns the type of this application: it stands in front of the name of it.
     */
    public function getApplicationType():String
    {
      return applicationType;
    }
    /**
     * Returns the menu of this application as an xml string.
     */
    public function getMenuxml():String
    {
      return menuxml;
    }
    /**
     * Returns the lowest level of the messages to be displayed by the tracer of this application.
     */
    public function getTraceLevel():int
    {
      return traceLevel;
    }
    /**
     * Sets the lowest level of the messages to be displayed by the tracer of this application
     * and turns the tracing itself on or off accordingly. Level nine means no logging at all,
     * so it switches the tracing off and no tracer is created for it at all. See the tracing
     * levels above. Any level out of the range is corrected to the closest allowed one.
     * @param newTraceLevel the lowest level of the messages to be displayed, from zero to nine
     */
    public function setTraceLevel(newTraceLevel:int):void
    {
      if (application.isTraced(1)) application.trace("<Application setTraceLevel> called.", 1);
      if (application.isTraced(0)) application.trace("<Application setTraceLevel> newTraceLevel: " + newTraceLevel, 0);
      const level:int = Math.max(0, Math.min(9, newTraceLevel));
      if (traceLevel != level)
      {
        traceLevel = level;
        traceIsEnabled = traceLevel < 9;
      // The tracer displays the level it is showing the messages of, so it has to hear every change
      // of that level, whoever it comes from: from the buttons of that tracer or from this code.
        getBaseEventDispatcher().dispatchEvent(new Event(EnumEvents.EVENT_TRACE_LEVEL_CHANGED()));
      }
    }
    /**
     * Returns true when a message of the given level would be taken by the trace method: the
     * application is not a production one, the tracing is on, the level of the message is high
     * enough and no message is being traced right now. The callers ask this before they build
     * their messages: "<" + this + " ...> e: " + e is an expensive string, and the messages of
     * every method of this framework are built thousands of times when a widget is opened or
     * closed, most of them under the level of the tracer, so they would be dropped anyway.
     * @param level the level of the message to be traced, from zero to nine
     */
    public function isTraced(level:int):Boolean
    {
      return level >= traceLevel && level <= 9 && traceIsEnabled && !inTrace && appEnv != EnumAppEnvs.appEnvPrd();
    }
    /**
     * Collects one message for the tracer of this application when that application is not a
     * production one and the level of the message is high enough. The tracing is a tool of the
     * developing and of the testing only: a production application drops every message it is
     * given, whatever level it stands on, and never creates a tracer at all.
     * The message is not displayed right here, only stored, and it is stored only while the
     * source of it has not filled this frame up yet.
     * A single burst of this framework produces thousands of messages inside one frame: one
     * swipe of a scrolled surface logs the same handful of methods hundreds of times, with
     * different coordinates only. Neither a human nor a text field can follow that, so every
     * source is sampled instead: the first messages of it are kept and the rest of them are
     * counted only, and the whole batch is handed over to the tracer on the next frame, see the
     * enterFrameDisplayTraces method below.
     * @param message the message to be displayed
     * @param level the level of that message, from zero to nine
     */
    public function trace(message:Object, level:int = 0):void
    {
      // The environment of the application decides this before anything else does: a released
      // application traces nothing at all, so it carries no tracer and no message of one.
      if (appEnv == EnumAppEnvs.appEnvPrd())
      {
        return;
      }
      if (!traceIsEnabled || inTrace)
      {
        return;
      }
      if (level < 0 || level > 9 || level < traceLevel)
      {
        return;
      }
      // These are created on demand: the super call of this class logs already, and the tracer keeps
      // nothing of this application, so it can be created at any moment, even by the very first
      // message of a failing initialization.
      if (tracesToDisplay == null)
      {
        tracesToDisplay = new Array();
        tracesPerSource = new Object();
      }
      const source:String = sourceOfMessage("" + message);
      const sourceCount:int = int(tracesPerSource[source]) + 1;
      tracesPerSource[source] = sourceCount;
      if (sourceCount <= TRACESPERSOURCE && tracesToDisplay.length < MAXTRACESPERFRAME)
      {
        tracesToDisplay.push(messageToDisplay(message, level));
      }
      else
      {
        tracesSuppressed++;
      }
      // a listener that is registered already is not registered twice by this call
      addEventListener(Event.ENTER_FRAME, enterFrameDisplayTraces);
    }
    /**
     * Returns the layer the toast messages stand on (see the ToastManager), building it on
     * the first call. It is the topmost child of the stage, so it stands over this whole
     * application (the tracer and the alerts of the foreground as well) and over everything
     * put straight onto the stage, a picture or a video opened in fullscreen for example.
     * And it stays so: every object added onto the stage later on puts it back onto the
     * top, and so does every call of this method, every new toast. Before this application
     * reaches the stage it stands on the top of this application, and it is moved onto the
     * stage as soon as this application gets there. It catches no click itself, only the
     * toasts standing on it do.
     */
    public function getToastLayer():Sprite
    {
      if (toastLayer == null)
      {
        toastLayer = new Sprite();
        toastLayer.name = "toastLayer";
        toastLayer.mouseEnabled = false;
      }
      toastLayerUp();
      return toastLayer;
    }
    /**
     * Puts the layer of the toast messages onto the top of the stage, or onto the top of
     * this application while it has no stage, see getToastLayer. It takes the position of
     * this application on the stage, so a toast stands on the stage exactly where it would
     * stand on this application.
     */
    private function toastLayerUp():void
    {
      if (toastLayer == null)
      {
        return;
      }
      const container:DisplayObjectContainer = stage != null ? stage : this;
      if (toastLayer.parent != container)
      {
        container.addChild(toastLayer);
      }
      else if (container.getChildIndex(toastLayer) != container.numChildren - 1)
      {
        container.setChildIndex(toastLayer, container.numChildren - 1);
      }
      if (container == stage)
      {
        // a listener that is registered already is not registered twice by this call
        stage.addEventListener(Event.ADDED, stageChildAdded);
        toastLayer.transform.matrix = transform.concatenatedMatrix;
      }
      else
      {
        toastLayer.transform.matrix = new Matrix();
      }
    }
    /**
     * An object has been added somewhere under the stage: when it is a child of the stage
     * itself, it would cover the toast messages, so their layer is put back onto the top.
     * @param e the added event
     */
    private function stageChildAdded(e:Event):void
    {
      if (toastLayer != null && e.target != toastLayer && e.target is DisplayObject
        && DisplayObject(e.target).parent == stage)
      {
        toastLayerUp();
      }
    }
    /**
     * Takes the layer of the toast messages off the stage and back onto this application,
     * when this application is leaving the stage, or off everything when it is destroyed.
     * @param ontoThisApplication true when the layer has to stand on this application
     */
    private function toastLayerOffStage(ontoThisApplication:Boolean):void
    {
      if (stage != null)
      {
        stage.removeEventListener(Event.ADDED, stageChildAdded);
      }
      if (toastLayer == null)
      {
        return;
      }
      if (ontoThisApplication)
      {
        addChild(toastLayer);
        toastLayer.transform.matrix = new Matrix();
      }
      else if (toastLayer.parent != null)
      {
        toastLayer.parent.removeChild(toastLayer);
      }
    }
    /**
     * Brings the tracer of this application in front of everything else on this
     * application. Every object that is added later on covers it, so it has to be brought
     * up again and again. The toast messages stand over it, on a layer of their own on the
     * stage (see getToastLayer).
     */
    public function tracerUp():void
    {
      if (tracer != null)
      {
        setChildIndex(tracer, numChildren - 1);
      }
    }
    /**
     * Opens the tracer of this application, creating it first when no message has reached it yet.
     * The level of the tracing can be set on the buttons of that tracer, and level nine means
     * that no message is ever collected, so the one debugging still has to be able to bring the
     * tracer onto the screen to leave that level behind.
     */
    public function tracerOpen():void
    {
      createTracerIfNecessary();
      tracerUp();
      tracer.open();
    }
    /**
     * Tells whether a bright shadow is needed behind a text of the given color: a dark
     * text needs a bright one to stay readable above a dark background.
     * @param color the color of that text as a hexadecimal string
     */
    public function brightShadowToApply(color:String):Boolean
    {
      if (application.isTraced(1)) application.trace("<Application brightShadowToApply> called.", 1);
      if (application.isTraced(0)) application.trace("<Application brightShadowToApply> color: " + color, 0);
      // the color arrives as a hexadecimal string of any length, so it is filled up with
      // zeros first and the six characters of the three components are taken of the end
      const padded:String = getComponentsConfig().getColorRgbInputZeros() + color;
      const rgb:String = padded.substr(padded.length - 6).toUpperCase();
      const bound:int = getComponentsConfig().getTextBrightDarkChangeBound();
      const bright:Boolean = componentOfColor(rgb, 0) < bound
        && componentOfColor(rgb, 2) < bound
        && componentOfColor(rgb, 4) < bound;
      if (application.isTraced(0)) application.trace("<Application brightShadowToApply> bright: " + bright, 0);
      return bright;
    }
    /**
     * Returns the font size belonging to the current size of the stage, kept between the
     * smallest and the biggest allowed one. An even number is answered: an odd font size
     * would make the halves of the elements built of it land on half pixels.
     */
    public function calcFontSizeFromStageSize():int
    {
      if (application.isTraced(1)) application.trace("<Application calcFontSizeFromStageSize> called.", 1);
      if (stage == null || getDynamicsConfig() == null || getComponentsConfig() == null)
      {
        if (application.isTraced(0)) application.trace("<Application calcFontSizeFromStageSize> there is nothing to calculate of yet.", 0);
        return FONT_SIZE_WITHOUT_STAGE;
      }
      const factor:Number = getDynamicsConfig().weAreInDesktopMode()
        ? getComponentsConfig().getFontSizeFactorDesktop()
        : getComponentsConfig().getFontSizeFactorMobile();
      var size:int = getDw() * factor;
      // an odd font size would make the halves of the elements built of it land on half
      // pixels, so the closest even one above it is answered instead
      if (size % 2 == 1)
      {
        size++;
      }
      if (size > getComponentsConfig().getMaxFontSize())
      {
        size = getComponentsConfig().getMaxFontSize();
      }
      if (size < getComponentsConfig().getMinFontSize())
      {
        size = getComponentsConfig().getMinFontSize();
      }
      if (application.isTraced(0)) application.trace("<Application calcFontSizeFromStageSize> size: " + size, 0);
      return size;
    }
    /**
     * Returns the font size every text of this application is really displayed with: the
     * size the three text formats of it stand on. That is the configured font size, or the
     * one calculated of the current size of the stage when this application asks for a
     * calculated one with a zero.
     * It is answered of the text formats themselves and not calculated again on purpose:
     * the height of a text field is measured by those very formats, so an element taking
     * its size from the font and its room from that height has to read one single size.
     * A freshly calculated one can differ from it for a moment - the objects of this
     * application are built before the stage has told it its real size - and an element
     * mixing the two lands on two different fonts at once: that is what used to draw the
     * icon of a label the size of a few pixels inside the full slot kept for it.
     */
    public function getFontSizeInUse():int
    {
      if (application.isTraced(1)) application.trace("<Application getFontSizeInUse> called.", 1);
      const textFormat:TextFormat = getDynamicsConfig() == null
        ? null
        : getDynamicsConfig().getTextFormatBright();
      const size:int = textFormat == null ? calcFontSizeFromStageSize() : int(textFormat.size);
      if (application.isTraced(0)) application.trace("<Application getFontSizeInUse> size: " + size, 0);
      return size;
    }
    /**
     * Gives every text of this application the font size belonging to the current size
     * of the stage. It does nothing when the font size is a fixed one.
     */
    public function setFontSizeFromStage():void
    {
      if (application.isTraced(1)) application.trace("<Application setFontSizeFromStage> called.", 1);
      if (getDynamicsConfig() == null)
      {
        if (application.isTraced(0)) application.trace("<Application setFontSizeFromStage> there is no displayed property to set yet.", 0);
        return;
      }
      if (getDynamicsConfig().getAppFontSize() != 0)
      {
        if (application.isTraced(0)) application.trace("<Application setFontSizeFromStage> the font size is a fixed one.", 0);
        return;
      }
      const size:int = calcFontSizeFromStageSize();
      if (lastCalculatedFontSize != size)
      {
        lastCalculatedFontSize = size;
        getDynamicsConfig().setAllFontSizes(size);
      }
    }
    /**
     * Sets the name of this application with an icon in front of it on the middleground.
     * @param iconName the icon to be displayed, an empty one means no icon at all
     */
    public function setApplicationNameWithIcon(iconName:String):void
    {
      if (application.isTraced(1)) application.trace("<Application setApplicationNameWithIcon> called.", 1);
      if (application.isTraced(0)) application.trace("<Application setApplicationNameWithIcon> iconName: " + iconName, 0);
      if (middleground != null)
      {
        middleground.setApplicationNameWithIcon(iconName);
      }
    }
    /**
     * Adds a widget into the given widget container of the middleground.
     * @param contentId the index of that widget container
     * @param widget the widget to be added
     */
    public function addWidget(contentId:int, widget:Widget):void
    {
      if (application.isTraced(1)) application.trace("<Application addWidget> called.", 1);
      if (application.isTraced(0)) application.trace("<Application addWidget> contentId: " + contentId, 0);
      if (application.isTraced(0)) application.trace("<Application addWidget> widget: " + widget, 0);
      if (middleground != null)
      {
        middleground.addWidget(contentId, widget);
      }
      else
      {
        if (isTraced(6)) this.trace("<Application addWidget> there is no middleground to add the widget into!", 6);
      }
    }
    /**
     * Closes a widget of the middleground.
     * @param widget the widget to be closed
     */
    public function closeWidget(widget:Widget):void
    {
      if (application.isTraced(1)) application.trace("<Application closeWidget> called.", 1);
      if (application.isTraced(0)) application.trace("<Application closeWidget> widget: " + widget, 0);
      if (middleground != null)
      {
        middleground.closeWidget(widget);
      }
      else
      {
        if (isTraced(6)) this.trace("<Application closeWidget> there is no middleground to close the widget of!", 6);
      }
    }
    /**
     * Handles the menu item that has been picked on the panel of the menu. The framework
     * itself only displays the picked item, the extenders of it do the work belonging to it.
     * @param selectedItem the menu item that has been picked
     */
    public function handleMenuSelect(selectedItem:String):void
    {
      if (application.isTraced(1)) application.trace("<Application handleMenuSelect> called.", 1);
      if (application.isTraced(0)) application.trace("<Application handleMenuSelect> selectedItem: " + selectedItem, 0);
      if (getForeground() == null)
      {
        if (application.isTraced(6)) application.trace("<Application handleMenuSelect> there is no foreground to display the answer on.", 6);
        return;
      }
      const uniqueString:String = getUtils().getRandomGuid();
      const okType:String = uniqueString + EnumOkCancel.OC_OK();
      const okFunction:Function = function(e:Event):void
      {
        getBaseEventDispatcher().removeEventListener(okType, okFunction);
        getForeground().closeAlert(uniqueString);
        e.stopImmediatePropagation();
      };
      // the ok is appended to the unique string here as well: the foreground gives
      // exactly this event string to the button of the answer
      getBaseEventDispatcher().addEventListener(okType, okFunction);
      getForeground().createAlert(selectedItem, uniqueString, true, false);
    }
    /**
     * Recalculates the dimensions of the content of every parent of the given object.
     * @param theObject the object the walking of the parents is started from
     */
    public function callContentSizeRecalc(theObject:DisplayObject):void
    {
      if (application.isTraced(1)) application.trace("<Application callContentSizeRecalc> called.", 1);
      if (application.isTraced(0)) application.trace("<Application callContentSizeRecalc> theObject: " + theObject, 0);
      callContentDimensionsRecalculation(theObject);
    }
    /**
     * Recalculates the dimensions of the content of every parent of the given object and
     * tells about every one of them it has performed that on.
     * @param theObject the object the walking of the parents is started from
     */
    public function callContentDimensionsRecalculation(theObject:DisplayObject):void
    {
      if (application.isTraced(1)) application.trace("<Application callContentDimensionsRecalculation> called.", 1);
      if (application.isTraced(0)) application.trace("<Application callContentDimensionsRecalculation> theObject: " + theObject, 0);
      var parentObject:DisplayObject = theObject;
      while (parentObject != null)
      {
        if (parentObject is ContentSingle)
        {
          ContentSingle(parentObject).contentDimensionsRecalculation();
          if (application.isTraced(0)) application.trace("<Application callContentDimensionsRecalculation> contentDimensionsRecalculation is performed on: " + ContentSingle(parentObject), 0);
        }
        parentObject = parentObject.parent;
      }
    }
    /**
     * Claims the given press for the handing over to the scrolling of a content. A press
     * bubbles up from the object it has happened on through every parent of it, the very
     * same event object to each of them, and the deepest one claims it first: only that one
     * hands it over, from its own place, so the closest content above the pressed object is
     * the one dragged (see findFirstParentContentSingleAndStartScrolling). A parent handing
     * it over from its own place would drag a content standing farther out, the layer of
     * the widgets for example, while the content under the press is being dragged by its
     * own mover.
     * Answer: true when the press has not been claimed yet, and it is claimed by now.
     * @param e the mouse down event of the press
     */
    public function claimPressForScrolling(e:Event):Boolean
    {
      if (e == null || e == scrollingPressEvent)
      {
        return false;
      }
      scrollingPressEvent = e;
      return true;
    }
    /**
     * Finds the closest content above the given object and starts the scrolling of it. An
     * element standing on a scrolled surface has to be draggable together with that surface.
     * Only that closest content is ever dragged: the contents standing in each other are
     * scrolled one by one, by a drag started inside each of them, so a drag started inside
     * an inner content never moves an outer one. A closest content that has nothing to be
     * scrolled, or that takes no drags from the others (enableScrollingFromOthers), takes
     * nothing: the drag moves nothing at all, the outer contents are never walked on to.
     * A drag that is running already is never taken away from the content it has been
     * started on, and a content being dragged already (its own mover pressed, which hands
     * its presses over as well) is not started again.
     * @param starterObject the object the walking of the parents is started from
     */
    public function findFirstParentContentSingleAndStartScrolling(starterObject:DisplayObject):void
    {
      if (application.isTraced(1)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> called.", 1);
      if (application.isTraced(0)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> starterObject: " + starterObject, 0);
      if (scrollingBaseScroll != null && scrollingBaseScroll.getScrolled())
      {
        if (application.isTraced(0)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> a content is being dragged already.", 0);
        return;
      }
      if (starterObject == null)
      {
        return;
      }
      var parentObject:DisplayObject = starterObject.parent;
      while (parentObject != null && !(parentObject is ContentSingle))
      {
        parentObject = parentObject.parent;
      }
      if (parentObject == null)
      {
        if (application.isTraced(0)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> there is no content above the object.", 0);
        return;
      }
      const contentSingle:ContentSingle = ContentSingle(parentObject);
      if (!contentSingle.enableScrollingFromOthers || !contentSingle.getBaseScroll().hasSomethingToScroll()
        || contentSingle.getBaseScroll().getScrolled())
      {
        if (application.isTraced(0)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> the closest content takes no drag: " + contentSingle, 0);
        return;
      }
      scrollingBaseScroll = contentSingle.getBaseScroll();
      scrollingBaseScroll.mouseDown(null);
      if (application.isTraced(0)) application.trace("<Application findFirstParentContentSingleAndStartScrolling> mouseDown is performed on: " + contentSingle, 0);
    }
    /**
     * Finds the closest button above the given object and takes the mouse pointer off it.
     * A button that is covered by something else never hears that the pointer has left it.
     * @param starterObject the object the walking of the parents is started from
     */
    public function findFirstParentButtonAndPerformOnRollOut(starterObject:DisplayObject):void
    {
      if (application.isTraced(1)) application.trace("<Application findFirstParentButtonAndPerformOnRollOut> called.", 1);
      if (application.isTraced(0)) application.trace("<Application findFirstParentButtonAndPerformOnRollOut> starterObject: " + starterObject, 0);
      if (starterObject != null)
      {
        var parentObject:DisplayObject = starterObject.parent;
        while (parentObject != null)
        {
          if (parentObject is ButtonText)
          {
            ButtonText(parentObject).onRollOut();
            if (application.isTraced(0)) application.trace("<Application findFirstParentButtonAndPerformOnRollOut> onRollOut is performed on: " + ButtonText(parentObject), 0);
            break;
          }
          else if (parentObject is ButtonLink)
          {
            ButtonLink(parentObject).onRollOut();
            if (application.isTraced(0)) application.trace("<Application findFirstParentButtonAndPerformOnRollOut> onRollOut is performed on: " + ButtonLink(parentObject), 0);
            break;
          }
          parentObject = parentObject.parent;
        }
      }
    }
    /**
     * Asks the one using this application for the permission of the camera. The asking
     * happens once only: the answer that has been given stands until this application
     * is started again, so asking a second time would change nothing.
     */
    public function askForCameraPermission():void
    {
      if (application.isTraced(1)) application.trace("<Application askForCameraPermission> called.", 1);
      if (askedForCameraPermission)
      {
        if (application.isTraced(0)) application.trace("<Application askForCameraPermission> the permission of the camera has been asked for already.", 0);
        return;
      }
      askedForCameraPermission = true;
      askPermissionOf(Camera.permissionManager);
    }
    /**
     * Asks the one using this application for the permission of the microphone. The
     * asking happens once only, see the askForCameraPermission above.
     */
    public function askForMicrophonePermission():void
    {
      if (application.isTraced(1)) application.trace("<Application askForMicrophonePermission> called.", 1);
      if (askedForMicrophonePermission)
      {
        if (application.isTraced(0)) application.trace("<Application askForMicrophonePermission> the permission of the microphone has been asked for already.", 0);
        return;
      }
      askedForMicrophonePermission = true;
      askPermissionOf(Microphone.permissionManager);
    }
    /**
     * Asks the one using this application for the permission of reading the files of the
     * device. The asking happens once only, see the askForCameraPermission above, and it
     * does not happen at all where that permission stands already: a desktop machine never
     * asks this question.
     */
    public function askForFilePermission():void
    {
      if (application.isTraced(1)) application.trace("<Application askForFilePermission> called.", 1);
      if (askedForFilePermission)
      {
        if (application.isTraced(0)) application.trace("<Application askForFilePermission> the permission of the files has been asked for already.", 0);
        return;
      }
      askedForFilePermission = true;
      if (File.permissionStatus == PermissionStatus.GRANTED)
      {
        if (application.isTraced(0)) application.trace("<Application askForFilePermission> the permission of the files stands already.", 0);
        return;
      }
      askPermissionOf(File.userDirectory);
    }
    /**
     * The width of this application is the one of the stage, so it cannot be set from
     * the outside: see the setSizeFromStageSize below.
     * @param newdw the new width
     */
    /**
     * Saves the state of this application onto the device: every value of it is asked
     * for from the collectState, and the whole state is written by the state manager.
     * It is called every time this application is sent to the background, the last
     * moment an application killed there is sure to be running, and it can be called
     * any other time as well.
     */
    public function saveState():void
    {
      if (application.isTraced(1)) application.trace("<Application saveState> called.", 1);
      if (stateManager == null)
      {
        if (isTraced(6)) this.trace("<Application saveState> there is no state manager to save the state with!", 6);
        return;
      }
      const state:Object = new Object();
      try
      {
        collectState(state);
      }
      catch (e:Error)
      {
        // a state that could not be collected in full is not written at all: a half one
        // would restore this application into a state it has never been in
        if (isTraced(7)) this.trace("<Application saveState> the state could not be collected: " + e.getStackTrace(), 7);
        return;
      }
      // written outside of the message: a message is built only when it is traced at all
      const written:Boolean = stateManager.writeState(state);
      if (application.isTraced(0)) application.trace("<Application saveState> the state is saved: " + written, 0);
    }
    /**
     * Restores the state kept on the device: every value of it is handed over to the
     * applyState. Nothing happens when there is no state kept at all.
     * It is called once, on the first frame after this application has reached the stage:
     * every extender has built its whole content by then, so every value has something
     * to be applied onto.
     */
    public function restoreState():void
    {
      if (application.isTraced(1)) application.trace("<Application restoreState> called.", 1);
      if (stateManager == null)
      {
        if (isTraced(6)) this.trace("<Application restoreState> there is no state manager to restore the state with!", 6);
        return;
      }
      const state:Object = stateManager.readState();
      if (state == null)
      {
        if (application.isTraced(0)) application.trace("<Application restoreState> there is no state to restore.", 0);
        return;
      }
      try
      {
        applyState(state);
      }
      catch (e:Error)
      {
        if (isTraced(7)) this.trace("<Application restoreState> the state could not be applied: " + e.getStackTrace(), 7);
      }
    }
    override public function setDw(newdw:int):void
    {
      if (application.isTraced(1)) application.trace("<Application setDw> called.", 1);
      if (application.isTraced(0)) application.trace("<Application setDw> newdw: " + newdw, 0);
      if (application.isTraced(1)) application.trace("<Application setDw> do nothing.", 1);
    }
    /**
     * The height of this application is the one of the stage, so it cannot be set from
     * the outside: see the setSizeFromStageSize below.
     * @param newdh the new height
     */
    override public function setDh(newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<Application setDh> called.", 1);
      if (application.isTraced(0)) application.trace("<Application setDh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<Application setDh> do nothing.", 1);
    }
    /**
     * The dimensions of this application are the ones of the stage, so they cannot be set
     * from the outside: see the setSizeFromStageSize below.
     * @param newdw the new width
     * @param newdh the new height
     */
    override public function setDwh(newdw:int, newdh:int):void
    {
      if (application.isTraced(1)) application.trace("<Application setDwh> called.", 1);
      if (application.isTraced(0)) application.trace("<Application setDwh> newdw: " + newdw, 0);
      if (application.isTraced(0)) application.trace("<Application setDwh> newdh: " + newdh, 0);
      if (application.isTraced(1)) application.trace("<Application setDwh> do nothing.", 1);
    }
    /**
     * The extenders of this class build every object of their own here.
     */
    protected function createObjects():void
    {
      if (application.isTraced(1)) application.trace("<Application createObjects> called.", 1);
    }
    /**
     * Puts the values of the state of this application into the given object: this one
     * puts the language and the displaying style there. The extenders of this class
     * override it, call this super and put their own values next to these, under keys
     * starting with their own name. A value has to be a simple one: a string, a number,
     * a boolean, or an array or an object of those.
     * @param state the object the values are put into
     */
    protected function collectState(state:Object):void
    {
      if (application.isTraced(1)) application.trace("<Application collectState> called.", 1);
      if (application.isTraced(0)) application.trace("<Application collectState> state: " + state, 0);
      if (labelManager != null)
      {
        state[STATE_LANG_CODE] = labelManager.getLang();
      }
      if (dynamicsConfig != null)
      {
        state[STATE_DISPLAYING_STYLE] = dynamicsConfig.getCurrentDisplayingStyle();
      }
    }
    /**
     * Applies the values of the given state onto this application: this one sets the
     * language and the displaying style kept there. The extenders of this class override
     * it, call this super and apply their own values after these. A value may be missing
     * - a state written by an older version of the application does not hold it -, so
     * every value has to be checked before it is applied.
     * @param state the object the values are read from
     */
    protected function applyState(state:Object):void
    {
      if (application.isTraced(1)) application.trace("<Application applyState> called.", 1);
      if (application.isTraced(0)) application.trace("<Application applyState> state: " + state, 0);
      if (state[STATE_LANG_CODE] is String && labelManager != null && state[STATE_LANG_CODE] != labelManager.getLang())
      {
        if (middleground != null)
        {
          middleground.setLangCode(state[STATE_LANG_CODE]);
        }
        else
        {
          labelManager.setLang(state[STATE_LANG_CODE]);
        }
      }
      if (state[STATE_DISPLAYING_STYLE] is String && dynamicsConfig != null && state[STATE_DISPLAYING_STYLE] != dynamicsConfig.getCurrentDisplayingStyle() && dynamicsConfig.hasDisplayingStyle(state[STATE_DISPLAYING_STYLE]))
      {
        dynamicsConfig.setCurrentDisplayingStyle(state[STATE_DISPLAYING_STYLE]);
      }
    }
    /**
     * Builds the three layers of the displayed application. It is not called by the
     * initialize of this class on purpose: an application drawing everything on its
     * own does not need any of them, so every extender asks for them by itself.
     * The size of the stage is taken at the end of it, so an extender calling this one
     * first - and that is the way every one of them starts - builds every object of its
     * own on the real size and on the real font size of this application.
     */
    protected function createLayers():void
    {
      if (application.isTraced(1)) application.trace("<Application createLayers> called.", 1);
      if (background == null)
      {
        background = new Background(this);
        addChild(background);
      }
      if (middleground == null)
      {
        middleground = new Middleground(this);
        addChild(middleground);
      }
      if (foreground == null)
      {
        foreground = new Foreground(this);
        addChild(foreground);
      }
      setSizeFromStageSize();
    }
    /**
     * Builds the panel of the settings. The middleground calls it once, when the
     * configuration of this application asks for that panel. The extenders of this class
     * override it to build their own panel, one extending PanelSettings.
     */
    public function createPanelSettings():PanelSettings
    {
      if (application.isTraced(1)) application.trace("<Application createPanelSettings> called.", 1);
      return new PanelSettings(this);
    }
    /**
     * The stage has been resized, so this application and every layer of it take the new
     * size of it. The extenders of this class follow that resizing here as well, they only
     * have to call this super.
     * The window of a desktop application is resized right after it has been opened: the
     * size the descriptor of it asks for is the size of the whole window, and the chrome
     * of that window is taken out of it by the window manager. So this is not a rare event
     * that happens when the one using the application drags the corner of the window: it
     * always happens, and an application that does not follow it keeps the height it was
     * started with, one title bar taller than the room it really has.
     * The font size of an application asking for a calculated one belongs to the size of
     * the stage, so the new size of it brings a new font size as well: the
     * setSizeFromStageSize below takes care of that one.
     * @param e the resize event of the stage
     */
    protected function stageResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<Application stageResized> called.", 1);
      if (application.isTraced(0)) application.trace("<Application stageResized> e: " + e, 0);
      setSizeFromStageSize();
    }
    /**
     * Gives this application and every layer of it the current size of the stage, kept
     * above the smallest size this framework is usable on.
     * The font size of an application asking for a calculated one is taken from that very
     * size, so it is settled here as well: this is the one place this application learns
     * how big it really is, and every later size of the stage comes through here too.
     * It can not wait for the resizing of the stage: the window of a desktop application
     * is always resized right after it has been opened, but an application filling the
     * whole screen of a mobile device is never resized at all, so the calculated font
     * size of it would never arrive and every element sizing itself of the font would
     * keep the size this framework had while there was no stage to measure.
     */
    protected function setSizeFromStageSize():void
    {
      if (application.isTraced(1)) application.trace("<Application setSizeFromStageSize> called.", 1);
      if (stage == null)
      {
        if (isTraced(6)) this.trace("<Application setSizeFromStageSize> stage is null!", 6);
        return;
      }
      super.setDwh(Math.max(getComponentsConfig().getAppSizeMinWidth(), stage.stageWidth), Math.max(getComponentsConfig().getAppSizeMinHeight(), stage.stageHeight));
      if (background != null)
      {
        background.setDwh(getDw(), getDh());
      }
      if (middleground != null)
      {
        middleground.setDwh(getDw(), getDh());
      }
      if (foreground != null)
      {
        foreground.setDwh(getDw(), getDh());
      }
      setFontSizeFromStage();
    }
    /**
     * Starts the waiting for the drawing of everything over again, once in the life of
     * this application. A delay of zero asks for no such drawing at all.
     */
    private function createStartupRefreshTimer():void
    {
      if (application.isTraced(1)) application.trace("<Application createStartupRefreshTimer> called.", 1);
      const delay:int = getComponentsConfig() == null
        ? 0
        : getComponentsConfig().getStartupRefreshDelay();
      if (startupRefreshDone || delay <= 0)
      {
        if (application.isTraced(1)) application.trace("<Application createStartupRefreshTimer> there is no drawing to wait for.", 1);
        return;
      }
      startupRefreshDone = true;
      dropStartupRefreshTimer();
      startupRefreshTimer = new Timer(delay, 1);
      startupRefreshTimer.addEventListener(TimerEvent.TIMER, startupRefreshTimerHandler);
      startupRefreshTimer.start();
      if (application.isTraced(0)) application.trace("<Application createStartupRefreshTimer> the drawing is waited for: " + delay, 0);
    }
    /**
     * Stops the timer of the drawing of everything over again and drops it.
     */
    private function dropStartupRefreshTimer():void
    {
      if (application.isTraced(1)) application.trace("<Application dropStartupRefreshTimer> called.", 1);
      if (startupRefreshTimer != null)
      {
        startupRefreshTimer.removeEventListener(TimerEvent.TIMER, startupRefreshTimerHandler);
        startupRefreshTimer.stop();
        startupRefreshTimer = null;
        if (application.isTraced(0)) application.trace("<Application dropStartupRefreshTimer> the timer of the drawing is dropped.", 0);
      }
    }
    /**
     * The waiting is over, so everything is drawn over again.
     * @param e the timer event of the single shot of the waiting
     */
    private function startupRefreshTimerHandler(e:TimerEvent):void
    {
      if (application.isTraced(1)) application.trace("<Application startupRefreshTimerHandler> called.", 1);
      if (application.isTraced(0)) application.trace("<Application startupRefreshTimerHandler> e: " + e, 0);
      dropStartupRefreshTimer();
      startupRefresh();
    }
    /**
     * Draws every text and every icon of this application over again, in the font size
     * and in the colors it stands on by now.
     * This is the answer of a machine that displays none of the icons built at the start:
     * on an android device every one of them stays invisible until something draws it
     * again, and the drawing that does reach the screen there is the one made a moment
     * after the application has really started - not the repeated filling of a surface
     * with the bitmap data it holds already, but the whole drawing, built of a bitmap
     * data the icon manager gives out again. That is exactly what the one using the
     * application does by hand when they change the displaying style or turn the screen,
     * the two things that were found to bring every missing icon up, and that is why this
     * one waits: the very same drawing made while the application was being built has
     * already happened and has not reached that screen.
     * The font sizes are what it is done through: every text format of this application
     * is set again with the size it carries at the moment, and the events of that setting
     * are the ones every text, every label and every icon of the framework already
     * follows, so nothing needs a new listener for this. No value of the application is
     * changed by it, so nothing of it is visible on a machine that had everything on the
     * screen anyway.
     */
    public function startupRefresh():void
    {
      if (application.isTraced(1)) application.trace("<Application startupRefresh> called.", 1);
      if (getDynamicsConfig() == null)
      {
        if (isTraced(6)) this.trace("<Application startupRefresh> there is no displayed property to draw again!", 6);
        return;
      }
      // the font size of the stage is taken first: the objects of this application were
      // built before the stage had told it its real size, and a size that has changed
      // since then is drawn with right here instead of being dispatched twice
      setFontSizeFromStage();
      getDynamicsConfig().setAllFontSizes(getFontSizeInUse());
      if (application.isTraced(0)) application.trace("<Application startupRefresh> everything is drawn again.", 0);
    }
    /**
     * Does the given work behind the alert telling that a long work is being done: that
     * alert is displayed on the foreground first, the work itself only begins a moment
     * later and the alert is closed as soon as that work is over.
     * The alert is one of the foreground, asked for without an ok button, so it carries no
     * answer at all and nothing but the closing below takes it away: the message of a work
     * that is being done is not something the one waiting for it has to click away.
     * That pause is what this is all about. This application has one single thread, and
     * the display list of it only reaches the screen between two frames of that thread, so
     * a work started right where the alert is asked for would hold the thread until it is
     * done and that alert would never be drawn at all: it would be closed in the very same
     * frame it has been built in. It is on the screen by the time the work begins here.
     * The alert is closed even when the work throws: the one waiting must not be left with
     * the message of a work that is not running any more.
     * A work that cannot be covered is done right away instead of being lost: there is no
     * foreground to display the alert on, no pause is configured at all, or another work is
     * being covered already.
     * @param work the function doing the whole work, it takes no argument at all
     */
    public function runWithLoading(work:Function):void
    {
      if (application.isTraced(1)) application.trace("<Application runWithLoading> called.", 1);
      if (application.isTraced(0)) application.trace("<Application runWithLoading> work: " + work, 0);
      if (work == null)
      {
        if (isTraced(6)) this.trace("<Application runWithLoading> there is no work to be done!", 6);
        return;
      }
      const delay:int = getComponentsConfig() == null
        ? 0
        : getComponentsConfig().getLoadingDelay();
      if (getForeground() == null || delay <= 0 || loadingWork != null)
      {
        if (application.isTraced(0)) application.trace("<Application runWithLoading> this work cannot be covered, so it is done right away.", 0);
        work();
        return;
      }
      loadingWork = work;
      loadingUniqueString = getUtils().getRandomGuid();
      // the alert becomes the active content of the foreground right away: it tells about
      // something that is happening now, so it must not wait behind another content
      getForeground().createAlert(EnumTextKeys.LOADING(), loadingUniqueString, false, false, true);
      dropLoadingTimer();
      loadingTimer = new Timer(delay, 1);
      loadingTimer.addEventListener(TimerEvent.TIMER, loadingTimerHandler);
      loadingTimer.start();
      if (application.isTraced(0)) application.trace("<Application runWithLoading> the alert of this work is displayed, the work begins in " + delay, 0);
    }
    /**
     * Stops the timer of the pause of a covered work and drops it.
     */
    private function dropLoadingTimer():void
    {
      if (application.isTraced(1)) application.trace("<Application dropLoadingTimer> called.", 1);
      if (loadingTimer != null)
      {
        loadingTimer.removeEventListener(TimerEvent.TIMER, loadingTimerHandler);
        loadingTimer.stop();
        loadingTimer = null;
        if (application.isTraced(0)) application.trace("<Application dropLoadingTimer> the timer of the covered work is dropped.", 0);
      }
    }
    /**
     * The alert of a long work is on the screen by now, so that work is done and the alert
     * is closed afterwards.
     * @param e the timer event of the single shot of the pause
     */
    private function loadingTimerHandler(e:TimerEvent):void
    {
      if (application.isTraced(1)) application.trace("<Application loadingTimerHandler> called.", 1);
      if (application.isTraced(0)) application.trace("<Application loadingTimerHandler> e: " + e, 0);
      dropLoadingTimer();
      // the notes of the work are finished before the work itself begins: a work that
      // throws must not leave this application believing that it is still going on, and
      // the next one asking for an alert would be left without it then
      const workToBeDone:Function = loadingWork;
      const alertToBeClosed:String = loadingUniqueString;
      loadingWork = null;
      loadingUniqueString = "";
      try
      {
        if (workToBeDone != null)
        {
          workToBeDone();
        }
      }
      finally
      {
        if (getForeground() != null)
        {
          getForeground().closeAlert(alertToBeClosed);
        }
      }
    }
    /**
     * Prepares the stage of this application and takes the size of it, together with the
     * font size belonging to that size: the configuration of this application has been
     * read while there was no stage to calculate one of yet.
     * The drawing of everything over again is started to be waited for here as well: this
     * is the moment this application really begins to be displayed.
     * @param e the added to stage event
     */
    override protected function addedToStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<Application addedToStage> called.", 1);
      if (application.isTraced(0)) application.trace("<Application addedToStage> e: " + e, 0);
      super.addedToStage(e);
      stage.align = StageAlign.TOP_LEFT;
      stage.scaleMode = StageScaleMode.NO_SCALE;
      stage.addEventListener(Event.RESIZE, stageResized, false, 0, true);
      // a toast displayed before this application has reached the stage stands on it, so
      // the layer of the toasts is moved onto the stage now
      toastLayerUp();
      setSizeFromStageSize();
      createStartupRefreshTimer();
      if (getPropertiesConfig().getStateKeepingEnabled())
      {
        NativeApplication.nativeApplication.addEventListener(Event.DEACTIVATE, nativeApplicationDeactivated, false, 0, true);
        NativeApplication.nativeApplication.addEventListener(Event.EXITING, nativeApplicationDeactivated, false, 0, true);
        if (!stateRestored)
        {
          addEventListener(Event.ENTER_FRAME, enterFrameRestoreState);
        }
      }
    }
    /**
     * Drops the listener of the resizing of the stage.
     * @param e the removed from stage event
     */
    override protected function removedFromStage(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<Application removedFromStage> called.", 1);
      if (application.isTraced(0)) application.trace("<Application removedFromStage> e: " + e, 0);
      if (stage != null)
      {
        stage.removeEventListener(Event.RESIZE, stageResized);
      }
      // the toasts leave the stage together with this application
      toastLayerOffStage(true);
      NativeApplication.nativeApplication.removeEventListener(Event.DEACTIVATE, nativeApplicationDeactivated);
      NativeApplication.nativeApplication.removeEventListener(Event.EXITING, nativeApplicationDeactivated);
      removeEventListener(Event.ENTER_FRAME, enterFrameRestoreState);
      super.removedFromStage(e);
    }
    /**
     * Prepares this application itself: its dispatcher tells this object as its source.
     */
    protected function initializeApp():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeApp> called.", 1);
      getBaseEventDispatcher().setParentObject(this);
    }
    /**
     * Builds the helper methods of the framework.
     */
    protected function initializeUtils():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeUtils> called.", 1);
      utils = new Utils(this);
    }
    /**
     * Builds the properties of this application.
     */
    protected function initializePropertiesConfig():void
    {
      if (application.isTraced(1)) application.trace("<Application initializePropertiesConfig> called.", 1);
      propertiesConfig = new PropertiesConfig(this);
    }
    /**
     * Builds the values every component of the framework is built of.
     */
    protected function initializeComponentsConfig():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeComponentsConfig> called.", 1);
      componentsConfig = new ComponentsConfig(this);
    }
    /**
     * Builds the displayed properties of this application.
     */
    protected function initializeDynamicsConfig():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeDynamicsConfig> called.", 1);
      dynamicsConfig = new DynamicsConfig(this);
    }
    /**
     * Builds the manager of the embedded background images.
     */
    protected function initializeBackgroundManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeBackgroundManager> called.", 1);
      backgroundManager = new BackgroundManager(this);
    }
    /**
     * Builds the manager of the cached files.
     */
    protected function initializeCacheManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeCacheManager> called.", 1);
      cacheManager = new CacheManager(this);
    }
    /**
     * Builds the manager of the context menu.
     */
    protected function initializeContextMenuManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeContextMenuManager> called.", 1);
      contextMenuManager = new ContextMenuManager(this);
    }
    /**
     * Builds the manager of the identifier of the device. It asks the name and the secret
     * of that identifier from the properties of the application, so it stands after them.
     */
    protected function initializeDeviceIdManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeDeviceIdManager> called.", 1);
      deviceIdManager = new DeviceIdManager(this);
    }
    /**
     * Builds the manager keeping the state of this application. It asks the name of that
     * state from the properties of the application, so it stands after them.
     */
    protected function initializeStateManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeStateManager> called.", 1);
      stateManager = new StateManager(this);
    }
    /**
     * Builds the manager of the embedded fonts.
     */
    protected function initializeFontManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeFontManager> called.", 1);
      fontManager = new FontManager(this);
    }
    /**
     * Builds the manager of the embedded emojis.
     */
    protected function initializeEmojiManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeEmojiManager> called.", 1);
      emojiManager = new EmojiManager(this);
    }
    /**
     * Builds the manager of the embedded icons.
     */
    protected function initializeIconManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeIconManager> called.", 1);
      iconManager = new IconManager(this);
    }
    /**
     * Builds the manager of the embedded sounds.
     */
    protected function initializeSoundManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeSoundManager> called.", 1);
      soundManager = new SoundManager(this);
    }
    /**
     * Builds the manager of the labels.
     */
    protected function initializeLabelManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeLabelManager> called.", 1);
      labelManager = new LabelManager(this);
    }
    /**
     * Builds the manager of the toast messages. It displays labels, so it stands after the
     * manager of those.
     */
    protected function initializeToastManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeToastManager> called.", 1);
      toastManager = new ToastManager(this);
    }
    /**
     * Builds the manager of the widgets.
     */
    protected function initializeWidgetManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeWidgetManager> called.", 1);
      widgetManager = new WidgetManager(this);
    }
    /**
     * Builds the manager of the servers of this application. It stands before the managers
     * talking to those servers, because the connections of theirs are built of the very
     * servers it holds.
     */
    protected function initializeServerManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeServerManager> called.", 1);
      serverManager = new ServerManager(this);
    }
    /**
     * Builds the manager of the url requests.
     */
    protected function initializeUrlRequestManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeUrlRequestManager> called.", 1);
      urlRequestManager = new UrlRequestManager(this);
    }
    /**
     * Builds the manager of the net connection.
     */
    protected function initializeNetConnectionManager():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeNetConnectionManager> called.", 1);
      netConnectionManager = new NetConnectionManager(this);
    }
    /**
     * Builds the one using this application.
     */
    protected function initializeUser():void
    {
      if (application.isTraced(1)) application.trace("<Application initializeUser> called.", 1);
      user = new User(this);
    }
    /**
     * Builds every configuration and every manager of the framework, in the order they
     * are needed in: every one of them may use the ones standing above it.
     */
    private function initialize():void
    {
      if (application.isTraced(1)) application.trace("<Application initialize> called.", 1);
      initializeApp();
      initializeUtils();
      initializePropertiesConfig();
      initializeComponentsConfig();
      initializeDynamicsConfig();
      initializeBackgroundManager();
      initializeCacheManager();
      initializeContextMenuManager();
      initializeDeviceIdManager();
      initializeStateManager();
      initializeFontManager();
      initializeEmojiManager();
      initializeIconManager();
      initializeSoundManager();
      initializeLabelManager();
      initializeToastManager();
      initializeWidgetManager();
      initializeServerManager();
      initializeUrlRequestManager();
      initializeNetConnectionManager();
      initializeUser();
      // the addresses of the active servers are asked over http, so the refreshing of
      // them is started when the manager carrying that request stands as well
      if (serverManager != null)
      {
        serverManager.startRefreshingServers();
      }
    }
    /**
     * This application has been sent to the background, or it is being closed: this is
     * the last moment it is sure to be running, so its state is saved.
     * @param e the deactivate or the exiting event of the native application
     */
    private function nativeApplicationDeactivated(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<Application nativeApplicationDeactivated> called.", 1);
      if (application.isTraced(0)) application.trace("<Application nativeApplicationDeactivated> e: " + e, 0);
      saveState();
    }
    /**
     * The first frame after this application has reached the stage: its content is built
     * by now, so the state kept on the device is restored, once in the life of it.
     * @param e the enter frame event
     */
    private function enterFrameRestoreState(e:Event):void
    {
      if (application.isTraced(0)) application.trace("<Application enterFrameRestoreState> called.", 0);
      removeEventListener(Event.ENTER_FRAME, enterFrameRestoreState);
      stateRestored = true;
      restoreState();
    }
    /**
     * Puts the given permission manager into the row of the ones to be asked and starts
     * that row when there is nothing being asked at the moment.
     * A machine displays one single permission question at a time: a second asking that
     * arrives while the question of the first one stands is refused by the runtime with
     * an error, and the answer of the refused one never arrives at all. So the camera and
     * the microphone of a camera object - both asked for while that object is landing on
     * the stage - are asked for one after the other here instead.
     * @param permissionManager the object asking for the permission: the PermissionManager
     *                          of a device, or a File for the permission of the files
     */
    private function askPermissionOf(permissionManager:EventDispatcher):void
    {
      if (application.isTraced(1)) application.trace("<Application askPermissionOf> called.", 1);
      if (application.isTraced(0)) application.trace("<Application askPermissionOf> permissionManager: " + permissionManager, 0);
      if (permissionManager == null)
      {
        if (application.isTraced(6)) application.trace("<Application askPermissionOf> there is no permission manager to ask!", 6);
        return;
      }
      permissionManagersToAsk.push(permissionManager);
      askNextPermission();
    }
    /**
     * Asks for the first permission of the row of the ones waiting to be asked for. It
     * does nothing while there is a question standing already: the answer of that one is
     * the moment the next question of the row is asked at.
     */
    private function askNextPermission():void
    {
      if (application.isTraced(1)) application.trace("<Application askNextPermission> called.", 1);
      if (permissionManagerAsked != null)
      {
        if (application.isTraced(0)) application.trace("<Application askNextPermission> there is a permission being asked for already.", 0);
        return;
      }
      if (permissionManagersToAsk.length < 1)
      {
        if (application.isTraced(0)) application.trace("<Application askNextPermission> there is no permission left to ask for.", 0);
        return;
      }
      permissionManagerAsked = permissionManagersToAsk.shift() as EventDispatcher;
      permissionManagerAsked.addEventListener(PermissionEvent.PERMISSION_STATUS, permissionStatusArrived);
      try
      {
        // both a PermissionManager and a File have this method, they share no type of it
        Object(permissionManagerAsked).requestPermission();
      }
      catch (e:Error)
      {
        if (application.isTraced(7)) application.trace("<Application askNextPermission> the permission could not be asked for: " + e, 7);
        dropPermissionAsked();
        askNextPermission();
      }
    }
    /**
     * Takes the answer of the permission that has been asked for and asks for the next
     * one of the row. The answer itself is not read here: the objects using a device are
     * the ones the runtime tells whether that device is usable, through the muted
     * property and through the status event of it.
     * @param e the permission status event of that permission
     */
    private function permissionStatusArrived(e:PermissionEvent):void
    {
      if (application.isTraced(1)) application.trace("<Application permissionStatusArrived> called.", 1);
      if (application.isTraced(0)) application.trace("<Application permissionStatusArrived> e: " + e, 0);
      if (application.isTraced(0)) application.trace("<Application permissionStatusArrived> status: " + e.status, 0);
      dropPermissionAsked();
      askNextPermission();
    }
    /**
     * Lets the permission manager being asked at the moment go: its answer has arrived or
     * the question of it could not be asked at all.
     */
    private function dropPermissionAsked():void
    {
      if (application.isTraced(1)) application.trace("<Application dropPermissionAsked> called.", 1);
      if (permissionManagerAsked != null)
      {
        permissionManagerAsked.removeEventListener(PermissionEvent.PERMISSION_STATUS, permissionStatusArrived);
        permissionManagerAsked = null;
      }
    }
    /**
     * Returns the value of one component of a color.
     * @param rgb the six characters of the three components as a hexadecimal string
     * @param index the position that component starts at, so zero, two or four
     */
    private function componentOfColor(rgb:String, index:int):int
    {
      if (application.isTraced(1)) application.trace("<Application componentOfColor> called.", 1);
      if (application.isTraced(0)) application.trace("<Application componentOfColor> rgb: " + rgb, 0);
      if (application.isTraced(0)) application.trace("<Application componentOfColor> index: " + index, 0);
      return Number(getComponentsConfig().getColorHexToNumberString() + rgb.substr(index, 2));
    }
    // NOTE: none of the methods of the tracing below calls the trace of this class, and
    // that is on purpose: they are the sink every message is written into, so a message
    // of them would describe the displaying of the messages and recurse endlessly. The
    // same holds for the Tracer object itself, see the header comment lines of that one.
    /**
     * Returns the source of the given message: the object and the method that logged it. Every
     * message of this framework starts with those between angle brackets, and the messages
     * sharing them are the repeated ones to be counted instead of being displayed one by one.
     * @param message the message the source is taken from
     */
    private function sourceOfMessage(message:String):String
    {
      const closing:int = message.indexOf(">");
      return closing == -1 ? message : message.substring(0, closing + 1);
    }
    /**
     * Returns the given message with its timestamp and its level in front of it, shortened when
     * it is a longer one than allowed.
     * @param message the message to be displayed
     * @param level the level of that message
     */
    private function messageToDisplay(message:Object, level:int):String
    {
      dateTimeFormatter.setDateTimePattern("yyyy-MM-dd hh:mm:ss");
      const messageToWrite:String = "" + message;
      const shortened:String = messageToWrite.length < traceMaxLength ? messageToWrite
        : messageToWrite.substring(0, traceMaxLength - 3) + "...";
      return dateTimeFormatter.format(new Date()) + " ( " + level + (level >= 3 ? "!" : " ")
        + " ) |   " + shortened;
    }
    /**
     * Hands every message collected since the previous frame over to the tracer in one single
     * step, creating that tracer when the first messages have arrived. The sources that were
     * sampled report the number of the messages of them that are not displayed, so a burst
     * stays visible as a burst instead of disappearing without a word.
     * Tracing is suppressed while this runs: the methods called below log as well, and their
     * messages would describe the displaying of the messages.
     * @param e the enter frame event
     */
    private function enterFrameDisplayTraces(e:Event):void
    {
      removeEventListener(Event.ENTER_FRAME, enterFrameDisplayTraces);
      if (tracesToDisplay == null || tracesToDisplay.length == 0)
      {
        return;
      }
      inTrace = true;
      try
      {
        for (var source:String in tracesPerSource)
        {
          if (int(tracesPerSource[source]) > TRACESPERSOURCE)
          {
            tracesToDisplay.push(SUPPRESSEDMARGIN + source + " and "
              + (int(tracesPerSource[source]) - TRACESPERSOURCE) + " more messages of this source");
          }
        }
        if (tracesSuppressed > 0)
        {
          tracesToDisplay.push(SUPPRESSEDMARGIN + tracesSuppressed
            + " messages are not displayed from this frame");
        }
      // The messages do not open the tracer, they only bring the button of it onto the screen: the
      // one debugging is the one deciding when the log covers the application.
        createTracerIfNecessary();
        tracerUp();
        tracer.trace(tracesToDisplay);
      }
      finally
      {
        tracesToDisplay.splice(0, tracesToDisplay.length);
        tracesPerSource = new Object();
        tracesSuppressed = 0;
        inTrace = false;
      }
    }
    /**
     * Creates the tracer of this application when it does not exist yet. A created tracer
     * displays the button of itself only: the log behind that button stays closed until it is
     * asked for.
     */
    private function createTracerIfNecessary():void
    {
      if (tracer == null)
      {
        tracer = new Tracer(this);
        addChild(tracer);
      }
    }
    /**
     * Destroys every helper object of this application: the helper methods, the configs, the
     * managers and the user, in the opposite order of the one they have been built in, so
     * that nothing is freed up before the objects reading it are.
     *
     * This one traces nothing at all, and it is the only method of this class that does not:
     * it runs after the super destroy, and that call has already cleared the very application
     * reference every trace of this class goes through.
     */
    private function destroyHelperObjects():void
    {
      if (user != null)
      {
        user.destroy();
      }
      if (netConnectionManager != null)
      {
        netConnectionManager.destroy();
      }
      if (urlRequestManager != null)
      {
        urlRequestManager.destroy();
      }
      if (serverManager != null)
      {
        serverManager.destroy();
      }
      if (widgetManager != null)
      {
        widgetManager.destroy();
      }
      if (toastManager != null)
      {
        toastManager.destroy();
      }
      if (labelManager != null)
      {
        labelManager.destroy();
      }
      if (soundManager != null)
      {
        soundManager.destroy();
      }
      if (iconManager != null)
      {
        iconManager.destroy();
      }
      if (emojiManager != null)
      {
        emojiManager.destroy();
      }
      if (fontManager != null)
      {
        fontManager.destroy();
      }
      if (stateManager != null)
      {
        stateManager.destroy();
      }
      if (deviceIdManager != null)
      {
        deviceIdManager.destroy();
      }
      if (contextMenuManager != null)
      {
        contextMenuManager.destroy();
      }
      if (cacheManager != null)
      {
        cacheManager.destroy();
      }
      if (backgroundManager != null)
      {
        backgroundManager.destroy();
      }
      if (dynamicsConfig != null)
      {
        dynamicsConfig.destroy();
      }
      if (componentsConfig != null)
      {
        componentsConfig.destroy();
      }
      if (propertiesConfig != null)
      {
        propertiesConfig.destroy();
      }
      if (utils != null)
      {
        utils.destroy();
      }
    }
    /**
     * Destroys this object and frees up everything.
     */
    override public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<Application destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<Application destroy> 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher().", 0);
      removeEventListener(Event.ENTER_FRAME, enterFrameDisplayTraces);
      removeEventListener(Event.ENTER_FRAME, enterFrameRestoreState);
      if (stage != null)
      {
        stage.removeEventListener(Event.RESIZE, stageResized);
      }
      // the layer of the toasts stands on the stage, so the super destroy below would not
      // take it off: it is taken off here, and the ToastManager destroys the toasts on it
      toastLayerOffStage(false);
      NativeApplication.nativeApplication.removeEventListener(Event.DEACTIVATE, nativeApplicationDeactivated);
      NativeApplication.nativeApplication.removeEventListener(Event.EXITING, nativeApplicationDeactivated);
      dropPermissionAsked();
      dropStartupRefreshTimer();
      dropLoadingTimer();
      if (application.isTraced(0)) application.trace("<Application destroy> 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      if (tracesToDisplay != null)
      {
        tracesToDisplay.splice(0, tracesToDisplay.length);
      }
      permissionManagersToAsk.splice(0);
      // the tracer is not a BaseSprite, so the super destroy below removes it from the display
      // list but cannot free it up: it has to be destroyed here, while it still has its stage
      if (tracer != null)
      {
        tracer.destroy();
        if (contains(tracer))
        {
          removeChild(tracer);
        }
      }
      if (application.isTraced(0)) application.trace("<Application destroy> 3: calling the super destroy.", 0);
      // the step 4 is logged before the super destroy on purpose: that one clears the
      // application reference of this object, so nothing can be traced after it
      if (application.isTraced(0)) application.trace("<Application destroy> 4: every reference and value should be reset to null, 0 or false.", 0);
      super.destroy();
      // The helper objects are freed up after the super destroy, because that one tears the
      // display list down and a child being destroyed still reads the values of the configs
      // and of the managers. The logging is switched off in front of them on purpose: all of
      // them do trace, they carry their own references of this application so those messages
      // would arrive, and a message arriving now would build a new tracer into an application
      // that has just been emptied. This is why this flag is not reset among the ones below.
      traceIsEnabled = false;
      destroyHelperObjects();
      inTrace = false;
      traceLevel = 0;
      tracesToDisplay = null;
      tracesPerSource = null;
      tracesSuppressed = 0;
      tracer = null;
      startupRefreshDone = false;
      stateRestored = false;
      loadingWork = null;
      loadingUniqueString = null;
      appEnv = null;
      utils = null;
      propertiesConfig = null;
      componentsConfig = null;
      dynamicsConfig = null;
      backgroundManager = null;
      cacheManager = null;
      contextMenuManager = null;
      deviceIdManager = null;
      stateManager = null;
      fontManager = null;
      emojiManager = null;
      iconManager = null;
      soundManager = null;
      labelManager = null;
      toastManager = null;
      widgetManager = null;
      serverManager = null;
      urlRequestManager = null;
      netConnectionManager = null;
      user = null;
      background = null;
      middleground = null;
      foreground = null;
      applicationType = "";
      menuxml = "";
      lastCalculatedFontSize = 0;
      permissionManagersToAsk = null;
      permissionManagerAsked = null;
      scrollingBaseScroll = null;
      scrollingPressEvent = null;
      toastLayer = null;
    }
  }
}
