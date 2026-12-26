const express = require('express');
const cors = require('cors');
const { RtcTokenBuilder, RtcRole } = require('agora-token');
const app = express();
app.use(cors());

app.get('/rtc/:channel/:role/:tokentype/:uid', (req, res) => {
  const appId = process.env.APP_ID;
  const appCert = process.env.APP_CERTIFICATE;
  const channelName = req.params.channel;
  const uid = parseInt(req.params.uid) || 0;
  const role = req.params.role === 'publisher' ? RtcRole.PUBLISHER : RtcRole.SUBSCRIBER;
  const expireTime = Math.floor(Date.now() / 1000) + 86400;
  const token = RtcTokenBuilder.buildTokenWithUid(appId, appCert, channelName, uid, role, expireTime, expireTime);
  res.json({ rtcToken: token });
});

app.listen(process.env.PORT || 8080, () => console.log('Sunucu aktif'));
