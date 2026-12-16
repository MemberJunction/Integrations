export * from './AdaptiveConnector.js';
export * from './AdaptiveCatalog.js';
export * from './AdaptiveAuth.js';
export * from './AdaptiveXml.js';

/**
 * Open App bootstrap entry: importing this module runs @RegisterClass decorators;
 * this no-op satisfies the loader's required startupExport at MJAPI boot.
 */
export function registerConnector(): void {
    /* registration happens on module import */
}
