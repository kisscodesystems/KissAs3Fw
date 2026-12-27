package com.kisscodesystems.KissAs3Fw.base
{
  import flash.events.EventDispatcher;
  import flash.events.IEventDispatcher;
  import flash.system.System;
  public class BaseEventDispatcher extends EventDispatcher
  {
    // the listeners added through this dispatcher, kept per event type (type -> Array of
    // listeners, every listener once), so removeAllListeners can take every one of them off
    // again; one dispatcher (the one of the application) holds thousands of them, and a
    // removal looks through the listeners of its own type only, once
    private var registeredEvents:Object;
    private var parentObject:Object = null;
    /**
     * Constructs the base event dispatcher and initializes the registered events store.
     * @param target the optional event target passed to the base EventDispatcher
     */
    public function BaseEventDispatcher(target:IEventDispatcher = null)
    {
      super(target);
      registeredEvents = new Object();
    }
    /**
     * Adds an event listener and records it so it can be removed automatically later. A
     * listener added again for the same type is recorded once only, the very way the
     * EventDispatcher itself registers it once.
     * @param type the event type
     * @param listener the listener function
     * @param useCapture whether the listener works in the capture phase
     * @param priority the listener priority
     * @param useWeakReference whether the listener is held with a weak reference
     */
    override public function addEventListener(type:String, listener:Function, useCapture:Boolean = false, priority:int = 0, useWeakReference:Boolean = true):void
    {
      super.addEventListener(type, listener, useCapture, priority, useWeakReference);
      // a function of the prototype of the store (toString for example) is no list
      var listeners:Array = registeredEvents[type] as Array;
      if (listeners == null)
      {
        listeners = new Array();
        registeredEvents[type] = listeners;
      }
      // compared by ==, the way the EventDispatcher compares them: two method closures of
      // the same method of the same object are equal even when they are not the same object
      for (var i:int = 0; i < listeners.length; i++)
      {
        if (listeners[i] == listener)
        {
          return;
        }
      }
      listeners.push(listener);
    }
    /**
     * Removes an event listener and drops every matching entry from the registered events store.
     * @param type the event type
     * @param listener the listener function
     * @param useCapture whether the listener worked in the capture phase
     */
    override public function removeEventListener(type:String, listener:Function, useCapture:Boolean = false):void
    {
      super.removeEventListener(type, listener, useCapture);
      const listeners:Array = registeredEvents[type] as Array;
      if (listeners != null)
      {
        // backwards, so a removal leaves the ones still to be looked at where they are
        for (var i:int = listeners.length - 1; i >= 0; i--)
        {
          if (listeners[i] == listener)
          {
            listeners.splice(i, 1);
          }
        }
        if (listeners.length == 0)
        {
          delete registeredEvents[type];
        }
      }
    }
    /**
     * Returns the parent object this dispatcher belongs to.
     */
    public function getParentObject():Object
    {
      return parentObject;
    }
    /**
     * Sets the parent object this dispatcher belongs to.
     * @param object the parent object
     */
    public function setParentObject(object:Object):void
    {
      parentObject = object;
    }
    /**
     * Returns the number of the listeners recorded by this dispatcher, every listener of
     * every type counted once.
     */
    public function getNumOfRegisteredListeners():int
    {
      var count:int = 0;
      for (var type:String in registeredEvents)
      {
        count += (registeredEvents[type] as Array).length;
      }
      return count;
    }
    /**
     * Removes every registered listener and optionally forces a garbage collection.
     * @param toCallSystemGc whether to force garbage collection after removing the listeners
     */
    public function removeAllListeners(toCallSystemGc:Boolean = true):void
    {
      for (var type:String in registeredEvents)
      {
        for each (var listener:Function in registeredEvents[type] as Array)
        {
          super.removeEventListener(type, listener);
        }
      }
      registeredEvents = new Object();
      if (toCallSystemGc)
      {
        systemGc();
      }
    }
    /**
     * Forces the Flash Player garbage collector to run several times.
     */
    private function systemGc():void
    {
      for (var i:int = 0; i < 10; i++)
      {
        System.gc();
      }
    }
    /**
     * Removes every listener, forces garbage collection and resets every reference.
     */
    public function destroy():void
    {
      removeAllListeners(false);
      systemGc();
      registeredEvents = null;
      parentObject = null;
    }
  }
}
