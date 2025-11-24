const Service = require('node-windows').Service;

// أنشئ الخدمة
const svc = new Service({
  name: 'KianServer',
  description: 'Node.js server for Flutter expenses app',
  script: 'D:\\kian1\\My-Projects\\Tire\\tire\\truck_tire\\server\\server.js',
  nodeOptions: [
    '--harmony',
    '--max_old_space_size=4096'
  ]
});

// عندما تُثبت الخدمة
svc.on('install', () => {
  console.log('✅ Service installed successfully!');
  svc.start();
  console.log('🚀 Server started automatically.');
});

// عند الخطأ
svc.on('error', (err) => {
  console.error('❌ Error installing service:', err);
});

svc.install();
