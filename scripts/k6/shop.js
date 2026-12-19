import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE_URL = __ENV.BASE_URL || 'http://shop.78.47.242.92.sslip.io';

export const options = {
  vus: Number(__ENV.VUS || 10),
  duration: __ENV.DURATION || '2m',
  thresholds: {
    http_req_failed: ['rate<0.02'],
    http_req_duration: ['p(95)<1500'],
  },
};

export default function () {
  const id = Math.floor(Math.random() * 100) + 1;

  let res = http.get(`${BASE_URL}/`);
  check(res, { 'home 200': (r) => r.status === 200 });

  res = http.get(`${BASE_URL}/search?q=shirt`);
  check(res, { 'search 200': (r) => r.status === 200 });

  res = http.get(`${BASE_URL}/product/${id}`);
  check(res, { 'product 200': (r) => r.status === 200 });

  // cart + checkout (session cookie via jar)
  const jar = http.cookieJar();
  jar.set(BASE_URL, 'sid', `k6-${__VU}-${__ITER}`);
  res = http.post(`${BASE_URL}/cart/add`, { product_id: String(id), qty: '1' });
  check(res, { 'cart add ok': (r) => r.status === 200 || r.status === 303 || r.status === 302 });

  res = http.get(`${BASE_URL}/cart`);
  check(res, { 'cart 200': (r) => r.status === 200 });

  res = http.post(`${BASE_URL}/checkout`, { name: 'Test', email: 'test@example.com', address: '123 Main' });
  check(res, { 'checkout ok': (r) => r.status === 200 || r.status === 303 || r.status === 302 });

  sleep(1);
}
