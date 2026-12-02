const http = require('http');
const { io } = require('socket.io-client');

const get = url => new Promise((resolve, reject) => http.get(url, r => {
    r.resume();
    r.on('end', () => (r.statusCode === 200 ? resolve() : reject(new Error(`${url}: ${r.statusCode}`))));
}).on('error', reject));

(async () => {
    await get('http://srv/');
    await get('http://srv:9090/metrics');

    const a = io('http://srv', { transports: [ 'websocket' ] });
    const b = io('http://srv', { transports: [ 'websocket' ] });
    const timer = setTimeout(() => {
        console.error('timeout');
        process.exit(1);
    }, 15000);
    let changes = 0;

    b.on('client-broadcast', data => {
        console.log('smoke test ok:', Buffer.from(data).toString());
        clearTimeout(timer);
        process.exit(0);
    });
    for (const s of [ a, b ]) {
        s.on('init-room', () => s.emit('join-room', 'room1'));
        s.on('room-user-change', () => {
            if (++changes === 3) {
                a.emit('server-broadcast', 'room1', Buffer.from('hello'), Buffer.from('iv'));
            }
        });
    }
})().catch(e => {
    console.error(e);
    process.exit(1);
});
