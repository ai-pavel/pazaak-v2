const paths={
  quick:'M13 2 4 14h7l-1 8 10-13h-8z',
  bet:'M3 7 9 3l6 4-6 4zM3 7v8l6 4 6-4V7M9 11v8M16 11l5 3-6 4m6-4v4l-6 4',
  league:'M4 21v-8h5v8m0 0V4h6v17m0 0V9h5v12M2 21h20',
  cup:'M6 4h12v4c0 5-3 8-6 8s-6-3-6-8zM6 6H2q0 6 5 6m11-6h4q0 6-5 6m-5 4v4m-4 1h8',
  deck:'M8 7h11v14H8zM5 16 2 4l11-2 .6 2M14 11l2 3-2 3-2-3z',
  score:'m12 2 8 5v9l-8 6-8-6V7zM8 10l4 4 4-4M8 14l4 4 4-4',
  rules:'M12 6Q8 3 2 5v14q6-2 10 1 4-3 10-1V5q-6-2-10 1v14',
  music:'M9 17V5l12-2v12M9 9l12-2M9 17a3.5 3 0 1 1-7 0 3.5 3 0 1 1 7 0M21 15a3.5 3 0 1 1-7 0 3.5 3 0 1 1 7 0',
  sound:'M3 9h4l5-5v16l-5-5H3zM16 9q3 3 0 6M19 6q6 6 0 12',
  coin:'M12 2 21 7v10l-9 5-9-5V7zM15 8H9v8h6M7 12h7',
  back:'M20 12H4m7-7-7 7 7 7',
  arrow:'M4 12h16m-7-7 7 7-7 7',
  close:'M6 6l12 12M18 6 6 18',
  rewind:'M4 5v6h6M4 11a8 8 0 1 1 2 7M12 8v5l3 1',
  check:'M4 12l5 5 11-11',
  audio:'M3 10v4m4-8v12m5-16v20m5-15v10m4-7v4'
};
function icon(id){
  return '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="'+paths[id]+'"/></svg>'
}
const emblem='<svg class="emblem" viewBox="0 0 60 48" aria-hidden="true"><path d="M18 38 5 34 14 5l9 3m19 30 13-4L46 5l-9 3M20 11h20v32H20zM30 19l6 8-6 8-6-8z"/><path fill="currentColor" d="m30 25 1.5 2-1.5 2-1.5-2z"/></svg>';

const modePaths={
  quick:'M55 21 35 54H49L44 79 66 44H51Z',
  bet:'M28 43a22 9 0 1 0 44 0a22 9 0 1 0-44 0v15a22 9 0 0 0 44 0V43M28 51a22 9 0 0 0 44 0M50 39l6 4-6 4-6-4Z',
  league:'M30 67V52H43V36H57V47H70V67ZM43 52V67M57 47V67M50 22l4 5-4 5-4-5Z',
  cup:'M36 32H64Q64 57 50 59Q36 57 36 32ZM36 37H28Q28 52 41 52M64 37H72Q72 52 59 52M50 59V68M39 69H61'
};
function modeArt(id){
  return `<svg viewBox="0 0 100 100" aria-hidden="true"><circle cx="50" cy="50" r="39" opacity=".38"/><circle cx="50" cy="50" r="34" stroke-dasharray="1 4"/><path d="${modePaths[id]}" stroke-width="2.4" stroke-linejoin="round"/></svg>`
}
