// PhotoReport Builder - code node "Code: aggregate items"

const items = $input.all();
const out = { json: { voice_text: '', text_body: '', photo_count: 0 }, binary: {} };
const voices = [];
const texts = [];
let photoIdx = 0;

for (const item of items) {
  const kind = item.json && item.json.kind;
  const hasBinaryPhoto = item.binary && item.binary.data;

  if (hasBinaryPhoto) {
    out.binary[`image_${photoIdx}`] = item.binary.data;
    photoIdx++;
  } else if (kind === 'voice' && item.json.transcript) {
    voices.push(item.json.transcript);
  } else if (kind === 'text' && item.json.body) {
    texts.push(item.json.body);
  }
}

out.json.voice_text = voices.join('\n\n');
out.json.text_body = texts.join('\n\n');
out.json.photo_count = photoIdx;
out.json.brigade_id = $('Set: ctx').first().json.brigade_id;
out.json.brigade_name = $('Set: ctx').first().json.brigade_name;
out.json.object_id = $('Set: ctx').first().json.object_id;
out.json.object_name = $('Set: ctx').first().json.object_name;
out.json.report_date = $('Set: ctx').first().json.report_date;

out.pairedItem = items.map((_, i) => ({ item: i }));
return [out];
