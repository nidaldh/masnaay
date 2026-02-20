// Web Serial API implementation for Flutter web
// This file provides JavaScript bindings for Web Serial API via Flutter platform channels

(function() {
  'use strict';

  // Check if Web Serial API is available
  if (!('serial' in navigator)) {
    console.warn('Web Serial API is not supported in this browser. Please use Chrome, Edge, or Opera.');
  }

  // Store port references
  const portStore = new Map();

  // Register Flutter platform channel handler
  window.addEventListener('flutter-initialized', function() {
    // Flutter web platform channels are available after initialization
    if (window._flutter && window._flutter.platform) {
      const platform = window._flutter.platform;
      
      // Register method channel handler
      platform.registerMethodChannel('com.mahaly/web_serial', {
        requestPort: function(filters) {
          if (!('serial' in navigator)) {
            return Promise.reject(new Error('Web Serial API not supported'));
          }
          
          return navigator.serial.requestPort({ filters: filters || [] })
            .then(function(port) {
              const portId = 'port_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
              const portInfo = {
                id: portId,
                name: port.getInfo ? (port.getInfo().usbVendorId + ':' + port.getInfo().usbProductId) : 'Serial Port',
                port: port
              };
              portStore.set(portId, port);
              return portInfo;
            })
            .catch(function(error) {
              console.error('Error requesting serial port:', error);
              return null;
            });
        },
        
        openPort: function(portInfo, config) {
          if (!portInfo || !portInfo.id) {
            return Promise.resolve(false);
          }
          
          const port = portStore.get(portInfo.id);
          if (!port) {
            return Promise.resolve(false);
          }
          
          const options = {
            baudRate: config.baudRate || 115200,
            dataBits: config.dataBits || 8,
            stopBits: config.stopBits || 1,
            parity: config.parity || 'none',
            bufferSize: config.bufferSize || 255,
            flowControl: config.flowControl || 'none'
          };
          
          return port.open(options)
            .then(function() {
              return true;
            })
            .catch(function(error) {
              console.error('Error opening serial port:', error);
              return false;
            });
        },
        
        write: function(portInfo, data) {
          if (!portInfo || !portInfo.id) {
            return Promise.reject(new Error('Port not connected'));
          }
          
          const port = portStore.get(portInfo.id);
          if (!port) {
            return Promise.reject(new Error('Port not found'));
          }
          
          const writer = port.writable.getWriter();
          const uint8Array = new Uint8Array(data);
          
          return writer.write(uint8Array)
            .then(function() {
              return writer.releaseLock();
            })
            .catch(function(error) {
              writer.releaseLock();
              throw error;
            });
        },
        
        closePort: function(portInfo) {
          if (!portInfo || !portInfo.id) {
            return Promise.resolve();
          }
          
          const port = portStore.get(portInfo.id);
          if (!port) {
            return Promise.resolve();
          }
          
          portStore.delete(portInfo.id);
          return port.close()
            .catch(function(error) {
              console.error('Error closing serial port:', error);
            });
        },
        
        getPorts: function() {
          // Web Serial API doesn't allow listing ports without user interaction
          return Promise.resolve([]);
        }
      });
    }
  });

  // Fallback: Direct function access for compatibility
  window.flutter_web_serial = {
    requestPort: function(filters) {
      if (!('serial' in navigator)) {
        return Promise.reject(new Error('Web Serial API not supported'));
      }
      return navigator.serial.requestPort({ filters: filters || [] })
        .then(function(port) {
          const portId = 'port_' + Date.now();
          const portInfo = { id: portId, port: port };
          portStore.set(portId, port);
          return portInfo;
        });
    }
  };
})();

