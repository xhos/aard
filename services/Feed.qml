import QtQuick

Timer {
  id: feed
  required property string url
  required property int every
  property bool stale: true
  signal received(string text)

  interval: stale ? 60000 : every
  running: true
  repeat: true
  triggeredOnStart: true
  onTriggered: {
    const request = new XMLHttpRequest();
    request.onreadystatechange = () => {
      if (request.readyState !== XMLHttpRequest.DONE) return;
      feed.stale = request.status !== 200;
      if (!feed.stale) feed.received(request.responseText);
    };
    request.open("GET", url);
    request.send();
  }
}
