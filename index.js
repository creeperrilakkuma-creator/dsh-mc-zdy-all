/**
 * Host half of the UI studio bundle.
 *
 * Everything the studio draws lives in the Client half (`client.js`): a token
 * layer stacked over the active theme, one app-wide stylesheet, and the
 * sidebar entry plus central panel. The Host half only has to exist so the
 * bundle shows up as one loader row, which is what makes the Client half load.
 */
export function apply() {}
