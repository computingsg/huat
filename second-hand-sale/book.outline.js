'use strict';
// What books/tools/outline.js presses before it copies a part of this mission's page for the books.
// The Cheat part shows its cards only when the practice record holds at least four sales.
// So the copy adds the six made-up sales first, as a team would in the Record part.
module.exports = { before: { 'build-and-break/Cheat': [{ part: 'Record', button: 'Add six made-up sales' }] } };
