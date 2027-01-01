// Kiểm tra firestore.rules bằng trình giả lập Firestore chính thức của Google.
// Không đụng tới project Firebase thật. Cần Java 25 và Node 22 trở lên.
// Chạy ở thư mục gốc của dự án (lần đầu tự tải trình giả lập, khoảng 180 MB):
//
//   npx firebase-tools@16 emulators:exec --only firestore --project demo-dau-gia --config firebase.emulator.json "node --test tools/test_rules.mjs"
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { describe, test } from 'node:test';

const HOST = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8085';
const PROJECT = 'demo-dau-gia';
const ROOT = `projects/${PROJECT}/databases/(default)/documents`;
const API = `http://${HOST}/v1/${ROOT}`;

// ---------- Gửi yêu cầu như một người dùng ----------

/** Bỏ qua rules, chỉ dùng để tạo dữ liệu nền. */
const ADMIN = Symbol('admin');
const KHACH = null; // chưa đăng nhập

const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');

function headers(uid) {
  const h = { 'content-type': 'application/json' };
  if (uid === KHACH) return h;
  if (uid === ADMIN) return { ...h, authorization: 'Bearer owner' };
  const now = Math.floor(Date.now() / 1000);
  // Trình giả lập nhận token không chữ ký.
  const token = `${b64({ alg: 'none', typ: 'JWT' })}.${b64({
    sub: uid,
    user_id: uid,
    aud: PROJECT,
    iss: `https://securetoken.google.com/${PROJECT}`,
    iat: now,
    exp: now + 3600,
    auth_time: now,
    firebase: { sign_in_provider: 'password', identities: {} },
  })}.`;
  return { ...h, authorization: `Bearer ${token}` };
}

async function call(uid, url, body, lanGui = 1) {
  const res = await fetch(url, {
    method: body ? 'POST' : 'GET',
    headers: headers(uid),
    body: body && JSON.stringify(body),
  });
  const json = await res.json();
  if (res.ok) return 'được';
  const { status, message } = (Array.isArray(json) ? json[0] : json).error;
  if (status === 'NOT_FOUND') return 'được'; // rules cho đọc, chỉ là chưa có dữ liệu
  if (status === 'PERMISSION_DENIED' || status === 'UNAUTHENTICATED') return 'bị chặn';
  // Tranh chấp với lượt ghi khác: gửi lại, như SDK trên điện thoại.
  if (status === 'ABORTED' && lanGui < 5) return call(uid, url, body, lanGui + 1);
  throw new Error(`${status}: ${message}`);
}

const NOW = Symbol('giờ server');
const inc = (n) => ({ inc: n });

function value(x) {
  if (x === null) return { nullValue: null };
  if (x instanceof Date) return { timestampValue: x.toISOString() };
  if (Number.isInteger(x)) return { integerValue: String(x) };
  if (typeof x === 'number') return { doubleValue: x };
  return { stringValue: x };
}

function write(path, data, { update = false } = {}) {
  const fields = {};
  const updateTransforms = [];
  for (const [fieldPath, x] of Object.entries(data)) {
    if (x === NOW) updateTransforms.push({ fieldPath, setToServerValue: 'REQUEST_TIME' });
    else if (x?.inc) updateTransforms.push({ fieldPath, increment: value(x.inc) });
    else fields[fieldPath] = value(x);
  }
  return {
    update: { name: `${ROOT}/${path}`, fields },
    ...(update && {
      updateMask: { fieldPaths: Object.keys(fields) },
      currentDocument: { exists: true },
    }),
    updateTransforms,
  };
}

const update = (path, data) => write(path, data, { update: true });
const xoa = (path) => ({ delete: `${ROOT}/${path}` });

const commit = (uid, writes) => call(uid, `${API}:commit`, { writes: [writes].flat() });
const duoc = async (uid, writes) => assert.equal(await commit(uid, writes), 'được');
const chan = async (uid, writes) => assert.equal(await commit(uid, writes), 'bị chặn');

// ---------- Dữ liệu mẫu: Đạt bán, Bình và Chi đặt giá ----------

const phut = (n) => new Date(Date.now() + n * 60_000);

const phien = (doi = {}) => ({
  title: 'Đồng hồ cổ',
  titleLower: 'đồng hồ cổ',
  description: 'Còn chạy tốt',
  category: 'Khác',
  imageUrl: null,
  imageBase64: null,
  startingPrice: 100_000,
  currentPrice: 100_000,
  bidIncrement: 10_000,
  sellerId: 'dat',
  sellerName: 'Đạt',
  highestBidderId: null,
  highestBidderName: null,
  bidCount: 0,
  startTime: phut(0),
  endTime: phut(10),
  status: 'active',
  createdAt: NOW,
  updatedAt: NOW,
  ...doi,
});

const DA_CO_GIA = {
  currentPrice: 150_000,
  highestBidderId: 'chi',
  highestBidderName: 'Chi',
  bidCount: 1,
};

async function coPhien(doi) {
  const id = randomUUID();
  await duoc(ADMIN, write(`auctions/${id}`, phien(doi)));
  return id;
}

/** Đúng hai lệnh ghi mà FirestoreBidService.placeBid gửi trong transaction. */
const luotDat = (uid, id, amount, { bid = {}, auction = {} } = {}) => [
  write(`auctions/${id}/bids/${randomUUID()}`, {
    auctionId: id,
    bidderId: uid,
    bidderName: uid,
    amount,
    createdAt: NOW,
    ...bid,
  }),
  update(`auctions/${id}`, {
    currentPrice: amount,
    highestBidderId: uid,
    highestBidderName: uid,
    bidCount: inc(1),
    updatedAt: NOW,
    ...auction,
  }),
];

// ---------- Kiểm tra ----------

describe('Hồ sơ người dùng', () => {
  const hoSo = { displayName: 'Bình', email: 'binh@example.com', phoneNumber: '0900000000' };

  test('đọc và sửa được hồ sơ của mình', async () => {
    await duoc('binh', write('users/binh', hoSo));
    assert.equal(await call('binh', `${API}/users/binh`), 'được');
  });

  test('không đọc được email, số điện thoại của người khác', async () => {
    assert.equal(await call('chi', `${API}/users/binh`), 'bị chặn');
    assert.equal(await call('chi', `${API}/users`), 'bị chặn');
    assert.equal(await call(KHACH, `${API}/users/binh`), 'bị chặn');
  });

  test('không sửa, không xóa được hồ sơ', async () => {
    await chan('chi', write('users/binh', hoSo));
    await chan('binh', xoa('users/binh'));
  });
});

describe('Đăng phiên đấu giá', () => {
  const dang = (doi) => write(`auctions/${randomUUID()}`, phien(doi));

  test('đăng được phiên hợp lệ', () => duoc('dat', dang()));

  for (const [ten, uid, doi] of [
    ['chưa đăng nhập', KHACH, {}],
    ['đăng hộ người khác', 'binh', {}],
    ['giờ kết thúc đã qua', 'dat', { endTime: phut(-1) }],
    ['giá khởi điểm bằng 0', 'dat', { startingPrice: 0, currentPrice: 0 }],
    ['giá khởi điểm là số lẻ', 'dat', { startingPrice: 1.5, currentPrice: 1.5 }],
    ['giá hiện tại khác giá khởi điểm', 'dat', { currentPrice: 200_000 }],
    ['bước giá bằng 0', 'dat', { bidIncrement: 0 }],
    ['bước giá âm', 'dat', { bidIncrement: -10_000 }],
    ['có sẵn lượt đặt giá', 'dat', { bidCount: 3 }],
    ['có sẵn người dẫn đầu', 'dat', { highestBidderId: 'chi' }],
    ['đăng ở trạng thái đã kết thúc', 'dat', { status: 'ended' }],
  ]) {
    test(`chặn: ${ten}`, () => chan(uid, dang(doi)));
  }
});

describe('Chủ phiên sửa, hủy, xóa', () => {
  const suaGia = { startingPrice: 200_000, currentPrice: 200_000, updatedAt: NOW };
  const huy = { status: 'cancelled', updatedAt: NOW };

  test('chưa ai đặt giá: sửa, hủy, xóa được', async () => {
    const id = await coPhien();
    await duoc('dat', update(`auctions/${id}`, suaGia));
    await duoc('dat', update(`auctions/${id}`, huy));
    await duoc('dat', xoa(`auctions/${id}`));
  });

  test('đã có người đặt giá: không sửa, hủy, xóa được', async () => {
    const id = await coPhien(DA_CO_GIA);
    await chan('dat', update(`auctions/${id}`, suaGia));
    await chan('dat', update(`auctions/${id}`, huy));
    await chan('dat', xoa(`auctions/${id}`));
  });

  test('người khác không sửa, hủy, xóa được', async () => {
    const id = await coPhien();
    await chan('binh', update(`auctions/${id}`, suaGia));
    await chan('binh', update(`auctions/${id}`, huy));
    await chan('binh', xoa(`auctions/${id}`));
  });

  test('không mở lại phiên đã hủy, không sửa phiên hết giờ', async () => {
    const daHuy = await coPhien({ status: 'cancelled' });
    await chan('dat', update(`auctions/${daHuy}`, { status: 'active', updatedAt: NOW }));
    const hetGio = await coPhien({ endTime: phut(-1) });
    await chan('dat', update(`auctions/${hetGio}`, { endTime: phut(10), updatedAt: NOW }));
  });
});

describe('Đặt giá', () => {
  test('đặt được khi cao hơn đúng một bước giá', async () => {
    const id = await coPhien(DA_CO_GIA);
    await duoc('binh', luotDat('binh', id, 160_000));
  });

  test('chặn giá thấp hơn, bằng, hoặc chưa đủ một bước giá', async () => {
    const id = await coPhien(DA_CO_GIA);
    await chan('binh', luotDat('binh', id, 140_000));
    await chan('binh', luotDat('binh', id, 150_000));
    await chan('binh', luotDat('binh', id, 150_001));
    await chan('binh', luotDat('binh', id, 159_999));
  });

  test('hai người cùng đặt một giá cùng lúc: chỉ một người được', async () => {
    const id = await coPhien(DA_CO_GIA);
    const ketQua = await Promise.all(
      ['an', 'binh'].map((uid) => commit(uid, luotDat(uid, id, 160_000))),
    );
    assert.deepEqual(ketQua.sort(), ['bị chặn', 'được']);
  });

  test('chặn khách, chủ phiên, phiên hết giờ, phiên đã hủy', async () => {
    const id = await coPhien();
    await chan(KHACH, luotDat('binh', id, 200_000));
    await chan('dat', luotDat('dat', id, 200_000));
    const hetGio = await coPhien({ endTime: phut(-1) });
    await chan('binh', luotDat('binh', hetGio, 200_000));
    const daHuy = await coPhien({ status: 'cancelled' });
    await chan('binh', luotDat('binh', daHuy, 200_000));
  });

  test('không đặt giá thay người khác', async () => {
    const id = await coPhien();
    await chan('binh', luotDat('chi', id, 200_000));
    await chan('binh', luotDat('binh', id, 200_000, { bid: { bidderId: 'chi' } }));
    await chan('binh', luotDat('binh', id, 200_000, { auction: { highestBidderId: 'chi' } }));
  });

  test('không gian lận số lượt, không sửa thông tin khác của phiên', async () => {
    const id = await coPhien();
    await chan('binh', luotDat('binh', id, 200_000, { auction: { bidCount: inc(2) } }));
    await chan('binh', luotDat('binh', id, 200_000, { auction: { title: 'Đã đổi' } }));
    await chan('binh', luotDat('binh', id, 200_000, { auction: { endTime: phut(60) } }));
  });

  test('lượt đặt phải đi kèm cập nhật giá, giờ lấy theo server', async () => {
    const id = await coPhien();
    await chan('binh', luotDat('binh', id, 200_000)[0]);
    await chan('binh', luotDat('binh', id, 200_000, { bid: { amount: 300_000 } }));
    await chan('binh', luotDat('binh', id, 200_000, { bid: { createdAt: phut(-60) } }));
  });

  test('chủ phiên không tạo được lượt đặt giá ảo khi sửa giá', async () => {
    const id = await coPhien();
    const [bid] = luotDat('dat', id, 200_000);
    const sua = update(`auctions/${id}`, {
      startingPrice: 200_000,
      currentPrice: 200_000,
      updatedAt: NOW,
    });
    await chan('dat', [bid, sua]);
    await duoc('dat', sua);
  });

  test('lịch sử đặt giá không sửa, không xóa được', async () => {
    const id = await coPhien();
    const luot = luotDat('binh', id, 200_000);
    await duoc('binh', luot);
    const path = luot[0].update.name.slice(ROOT.length + 1);
    await chan('binh', update(path, { amount: 1 }));
    await chan('binh', xoa(path));
    await chan('dat', xoa(path));
  });
});

describe('Đóng phiên khi hết giờ', () => {
  const dong = (id, doi) => update(`auctions/${id}`, { status: 'ended', updatedAt: NOW, ...doi });

  test('ai đăng nhập cũng đóng được phiên hết giờ, chỉ một lần', async () => {
    const id = await coPhien({ ...DA_CO_GIA, endTime: phut(-1) });
    await chan(KHACH, dong(id));
    await duoc('binh', dong(id));
    await chan('chi', dong(id));
  });

  test('chưa hết giờ thì không ai đóng được, kể cả chủ phiên', async () => {
    const id = await coPhien(DA_CO_GIA);
    await chan('binh', dong(id));
    await chan('dat', dong(id));
  });

  test('không đổi được giá hay người thắng lúc đóng', async () => {
    const id = await coPhien({ ...DA_CO_GIA, endTime: phut(-1) });
    await chan('binh', dong(id, { highestBidderId: 'binh' }));
    await chan('binh', dong(id, { currentPrice: 1 }));
  });
});

describe('Xem phiên và lịch sử đặt giá', () => {
  const lichSuCua = (uid) => ({
    structuredQuery: {
      from: [{ collectionId: 'bids', allDescendants: true }],
      where: {
        fieldFilter: { field: { fieldPath: 'bidderId' }, op: 'EQUAL', value: value(uid) },
      },
    },
  });

  test('đăng nhập thì xem được, khách thì không', async () => {
    const id = await coPhien();
    for (const url of [`${API}/auctions/${id}`, `${API}/auctions/${id}/bids`]) {
      assert.equal(await call('binh', url), 'được');
      assert.equal(await call(KHACH, url), 'bị chặn');
    }
    assert.equal(await call('binh', `${API}:runQuery`, lichSuCua('binh')), 'được');
    assert.equal(await call(KHACH, `${API}:runQuery`, lichSuCua('binh')), 'bị chặn');
  });
});
