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
 * ToastManager.
 * The manager of the toast messages: short messages telling the one using the
 * application about something that has happened, for example that the connection to the
 * server stands or that it has been closed.
 *
 * MAIN FEATURES:
 * - every message is a new Toast object standing on the very top of the application, on
 *   the layer of the toasts (see getToastLayer of the Application): that layer is the
 *   topmost child of the stage, so it stays over the whole application (the alerts of
 *   the foreground and the tracer as well) and over every object put onto the stage later
 *   on, a picture or a video opened in fullscreen too. A newer message never replaces an
 *   older one, the two of them are displayed at the same time, the newer one over the
 *   older one in depth
 * - a message is given by its message code (the text key of the text to be displayed),
 *   its message type (see EnumToastTypes, it decides the emoji in front of the text) and
 *   its close timeout in milliseconds, DEFAULT_CLOSE_TIMEOUT when it is not given
 * - a message with a close timeout closes itself once that time is over and it has no
 *   close button, a message with a close timeout of zero stays until the close button
 *   standing at its right is pressed
 * - the messages stand in the right bottom corner of the application, one above the
 *   other, the newest one at the bottom: the ones left move down when one is closed
 * - they follow the size of the application: a message is never wider than the half of
 *   it in desktop mode, or than the whole of it without the margins in mobile mode
 * - the destroy of the application takes the layer of the toasts off the stage, and the
 *   destroy of this manager destroys every message standing on it
 */
package com.kisscodesystems.KissAs3Fw.manager
{
  import com.kisscodesystems.KissAs3Fw.Application;
  import com.kisscodesystems.KissAs3Fw.base.BaseEventDispatcher;
  import com.kisscodesystems.KissAs3Fw.enum.EnumEvents;
  import com.kisscodesystems.KissAs3Fw.enum.EnumToastTypes;
  import com.kisscodesystems.KissAs3Fw.ui.Toast;
  import flash.events.Event;
  import flash.system.System;
  public class ToastManager
  {
    // the milliseconds a message is displayed for when its caller does not tell it
    public static const DEFAULT_CLOSE_TIMEOUT:int = 4000;
    protected var application:Application = null;
    // the messages displayed at the moment, in the order they have arrived in
    private var toasts:Array = null;
    /**
     * Constructs the manager of the toast messages, exiting if no application reference
     * is given. It starts to follow the size and the margin of the application.
     * @param applicationRef the application reference used for logging and services
     */
    public function ToastManager(applicationRef:Application):void
    {
      super();
      if (applicationRef != null)
      {
        application = applicationRef;
      }
      else
      {
        System.exit(1);
      }
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager> applicationRef: " + applicationRef, 0);
      toasts = new Array();
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), applicationResized);
      application.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_MARGIN_CHANGED(), applicationResized);
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager> constructed.", 1);
    }
    /**
     * Displays a new toast message on the top of the application, under the ones displayed
     * already. A message without a code, of an unknown type or of a negative timeout is
     * refused.
     * @param messageCode the text key of the text to be displayed, or a plain text
     * @param messageType the type of the message, an EnumToastTypes value
     * @param closeTimeout the milliseconds the message is displayed for, zero to keep it
     *                     until its close button is pressed
     * @return the new toast, null when the message has been refused
     */
    public function showToast(messageCode:String, messageType:String, closeTimeout:int = DEFAULT_CLOSE_TIMEOUT):Toast
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager showToast> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager showToast> messageCode: " + messageCode, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager showToast> messageType: " + messageType, 0);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager showToast> closeTimeout: " + closeTimeout, 0);
      if (messageCode == null || messageCode == "")
      {
        if (application.isTraced(6)) application.trace("<" + this + " ToastManager showToast> there is no message to be displayed!", 6);
        return null;
      }
      if (!EnumToastTypes.isToastType(messageType))
      {
        if (application.isTraced(6)) application.trace("<" + this + " ToastManager showToast> this is not a type of a toast!", 6);
        return null;
      }
      if (closeTimeout < 0)
      {
        if (application.isTraced(6)) application.trace("<" + this + " ToastManager showToast> the close timeout is negative!", 6);
        return null;
      }
      const toast:Toast = new Toast(application);
      toasts.push(toast);
      application.getToastLayer().addChild(toast);
      toast.setMessageType(messageType);
      toast.setMessageCode(messageCode);
      toast.setMaxWidth(getToastMaxWidth());
      toast.setCloseTimeout(closeTimeout);
      toast.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_CLOSED(), toastClosed);
      toast.getBaseEventDispatcher().addEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), toastResized);
      reposToasts();
      return toast;
    }
    /**
     * Closes the given toast message right away, the way its close button does it.
     * @param toast the toast to be closed, one displayed by this manager
     */
    public function closeToast(toast:Toast):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager closeToast> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager closeToast> toast: " + toast, 0);
      if (toasts.indexOf(toast) == -1)
      {
        if (application.isTraced(6)) application.trace("<" + this + " ToastManager closeToast> this toast is not displayed by this manager!", 6);
        return;
      }
      if (toast.getClosed())
      {
        // a toast closed already has dispatched its event before it was listened to
        removeToast(toast);
        return;
      }
      toast.close();
    }
    /**
     * Closes every toast message displayed at the moment.
     */
    public function closeAllToasts():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager closeAllToasts> called.", 1);
      // every closing takes one toast out of the array, so a copy of it is walked
      const toastsToClose:Array = toasts.concat();
      for (var i:int = 0; i < toastsToClose.length; i++)
      {
        closeToast(Toast(toastsToClose[i]));
      }
    }
    /**
     * Returns the toast messages displayed at the moment, the oldest one first. The array
     * is a copy: changing it changes nothing in this manager.
     */
    public function getToasts():Array
    {
      return toasts.concat();
    }
    /**
     * Returns the number of the toast messages displayed at the moment.
     */
    public function getNumOfToasts():int
    {
      return toasts.length;
    }
    /**
     * Returns the widest a toast message can be: the half of the application in desktop
     * mode, and the whole of it without the margins in mobile mode.
     */
    public function getToastMaxWidth():int
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager getToastMaxWidth> called.", 1);
      const margin:int = application.getDynamicsConfig().getAppMargin();
      if (application.getDynamicsConfig().weAreInDesktopMode())
      {
        return application.getDw() / 2;
      }
      return application.getDw() - 2 * margin;
    }
    /**
     * Places the toast messages into the right bottom corner of the application, one above
     * the other: the newest one stands at the bottom, the older ones above it.
     */
    protected function reposToasts():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager reposToasts> called.", 1);
      const margin:int = application.getDynamicsConfig().getAppMargin();
      var cy:int = application.getDh() - margin;
      var toast:Toast = null;
      for (var i:int = toasts.length - 1; i >= 0; i--)
      {
        toast = Toast(toasts[i]);
        cy -= toast.getDh();
        toast.setCxy(application.getDw() - margin - toast.getDw(), cy);
        cy -= margin;
      }
    }
    /**
     * Takes the given toast out of this manager and frees it up, then places the ones left
     * again. Every note of this manager is dropped before the destroy of that toast, so a
     * throwing destroy can not leave this manager holding a toast that is not there.
     * @param toast the toast to be removed
     */
    private function removeToast(toast:Toast):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager removeToast> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager removeToast> toast: " + toast, 0);
      const index:int = toasts.indexOf(toast);
      if (index == -1)
      {
        if (application.isTraced(6)) application.trace("<" + this + " ToastManager removeToast> this toast is not displayed by this manager!", 6);
        return;
      }
      toasts.splice(index, 1);
      // the listeners of this manager stand on the dispatcher of the toast, so its destroy
      // drops them as well
      toast.destroy();
      if (toast.parent != null)
      {
        toast.parent.removeChild(toast);
      }
      reposToasts();
    }
    /**
     * Takes away the toast that has been closed: by its timer, by its close button or by
     * the closeToast of this manager.
     * @param e the closed event of the toast
     */
    private function toastClosed(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager toastClosed> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager toastClosed> e: " + e, 0);
      removeToast(BaseEventDispatcher(e.target).getParentObject() as Toast);
    }
    /**
     * Places the toast messages again after one of them has taken a new size: a change of
     * the language or of the font size does that.
     * @param e the dimensions changed event of the toast
     */
    private function toastResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager toastResized> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager toastResized> e: " + e, 0);
      reposToasts();
    }
    /**
     * Gives every toast message the maximum width belonging to the new size of the
     * application and places them again into its corner.
     * @param e the dimensions or the margin changed event of the application
     */
    private function applicationResized(e:Event):void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager applicationResized> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager applicationResized> e: " + e, 0);
      const toastMaxWidth:int = getToastMaxWidth();
      for (var i:int = 0; i < toasts.length; i++)
      {
        Toast(toasts[i]).setMaxWidth(toastMaxWidth);
      }
      reposToasts();
    }
    /**
     * Destroys this object and frees up everything. The toasts are children of the
     * application, so the destroy of the application has freed them up already when this
     * runs from there: only the ones still standing are freed up here, the ones of a
     * manager destroyed on its own.
     */
    public function destroy():void
    {
      if (application.isTraced(1)) application.trace("<" + this + " ToastManager destroy> called.", 1);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager destroy> 1: unregister every event listener added to a dispatcher other than local_var.getBaseEventDispatcher().", 0);
      if (application.getBaseEventDispatcher() != null)
      {
        application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_DIMENSIONS_CHANGED(), applicationResized);
        application.getBaseEventDispatcher().removeEventListener(EnumEvents.EVENT_MARGIN_CHANGED(), applicationResized);
      }
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager destroy> 2: stopImmediatePropagation, bitmapData.dispose(), array.splice(0), etc.", 0);
      var toast:Toast = null;
      for (var i:int = 0; i < toasts.length; i++)
      {
        toast = Toast(toasts[i]);
        // a destroyed toast has no dispatcher any more
        if (toast.getBaseEventDispatcher() != null)
        {
          toast.destroy();
          if (toast.parent != null)
          {
            toast.parent.removeChild(toast);
          }
        }
      }
      toasts.splice(0);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager destroy> 3: calling the super destroy.", 0);
      if (application.isTraced(0)) application.trace("<" + this + " ToastManager destroy> 4: every reference and value should be reset to null, 0 or false.", 0);
      toast = null;
      toasts = null;
      application = null;
    }
  }
}
