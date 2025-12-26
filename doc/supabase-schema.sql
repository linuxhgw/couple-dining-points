-- ============================================
-- 情侣点餐积分小程序 - Supabase 数据库表结构
-- ============================================

-- 启用UUID扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. 用户表 (users)
-- ============================================
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    nickname VARCHAR(50) NOT NULL,
    avatar VARCHAR(50) NOT NULL, -- emoji
    password VARCHAR(255) NOT NULL, -- 加密存储
    points INTEGER DEFAULT 0 NOT NULL,
    order_count INTEGER DEFAULT 0 NOT NULL,
    exchange_count INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_users_username ON users(username);

-- ============================================
-- 2. 餐品表 (foods)
-- ============================================
CREATE TABLE foods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(20) NOT NULL, -- 全部/主食/饮料/甜点/小吃
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    points INTEGER NOT NULL, -- 积分奖励
    image VARCHAR(50) NOT NULL, -- emoji
    status VARCHAR(20) DEFAULT 'active' NOT NULL CHECK (status IN ('active', 'inactive')),
    available_for_checkin BOOLEAN DEFAULT FALSE NOT NULL, -- 是否上架到签到抽奖
    sales INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_foods_user_id ON foods(user_id);
CREATE INDEX idx_foods_category ON foods(category);
CREATE INDEX idx_foods_status ON foods(status);
CREATE INDEX idx_foods_available_for_checkin ON foods(available_for_checkin);

-- ============================================
-- 3. 兑换商品表 (exchange_items)
-- ============================================
CREATE TABLE exchange_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    points INTEGER NOT NULL, -- 所需积分
    stock INTEGER DEFAULT 0 NOT NULL,
    image VARCHAR(50) NOT NULL, -- emoji
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_exchange_items_user_id ON exchange_items(user_id);
CREATE INDEX idx_exchange_items_stock ON exchange_items(stock);

-- ============================================
-- 4. 纪念日表 (anniversaries)
-- ============================================
CREATE TABLE anniversaries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    date DATE NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('important', 'normal')),
    countdown INTEGER NOT NULL, -- 倒计时天数
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_anniversaries_date ON anniversaries(date);
CREATE INDEX idx_anniversaries_type ON anniversaries(type);

-- ============================================
-- 5. 经期记录表 (period_records)
-- ============================================
CREATE TABLE period_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    user_name VARCHAR(50) NOT NULL,
    cycle_days INTEGER NOT NULL, -- 周期天数
    period_days INTEGER NOT NULL, -- 经期天数
    last_period_date DATE NOT NULL, -- 上次经期开始日期
    next_period_date DATE NOT NULL, -- 下次经期预测日期
    status VARCHAR(20) DEFAULT 'normal' NOT NULL CHECK (status IN ('normal', 'pending')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_period_records_user_id ON period_records(user_id);

-- ============================================
-- 6. 签到记录表 (checkin_records)
-- ============================================
CREATE TABLE checkin_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    continuous_days INTEGER NOT NULL, -- 连续签到天数
    reward_type VARCHAR(20) NOT NULL CHECK (reward_type IN ('message', 'points', 'food')),
    reward_content TEXT NOT NULL, -- 奖励内容
    reward_points INTEGER DEFAULT 0, -- 奖励积分（整数，1-2）
    reward_food_id UUID REFERENCES foods(id) ON DELETE SET NULL, -- 奖励菜品ID
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建唯一约束：每个用户每天只能签到一次
CREATE UNIQUE INDEX idx_checkin_user_date ON checkin_records(user_id, date);

-- 创建索引
CREATE INDEX idx_checkin_records_user_id ON checkin_records(user_id);
CREATE INDEX idx_checkin_records_date ON checkin_records(date);

-- ============================================
-- 7. 摇一摇美食库表 (shake_foods)
-- ============================================
CREATE TABLE shake_foods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon VARCHAR(50) NOT NULL, -- emoji
    time_categories TEXT[] NOT NULL, -- 时间分类数组：breakfast/lunch/afternoon/dinner/latenight
    mood_categories TEXT[] NOT NULL, -- 心情分类数组：happy/tired/angry/sad/hungry/love
    use_count INTEGER DEFAULT 0 NOT NULL, -- 使用次数
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_shake_foods_user_id ON shake_foods(user_id);

-- ============================================
-- 8. 订单记录表 (orders)
-- ============================================
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE, -- 点餐者用户ID
    food_id UUID NOT NULL REFERENCES foods(id) ON DELETE CASCADE,
    food_creator_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE, -- 餐品创建者用户ID
    food_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    points INTEGER NOT NULL, -- 积分奖励
    status VARCHAR(20) DEFAULT 'completed' NOT NULL CHECK (status IN ('pending', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_food_id ON orders(food_id);
CREATE INDEX idx_orders_food_creator_id ON orders(food_creator_id);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);

-- ============================================
-- 9. 兑换记录表 (exchange_records)
-- ============================================
CREATE TABLE exchange_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE, -- 兑换者用户ID
    exchange_item_id UUID NOT NULL REFERENCES exchange_items(id) ON DELETE CASCADE,
    exchange_creator_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE, -- 商品创建者用户ID
    exchange_name VARCHAR(100) NOT NULL,
    points INTEGER NOT NULL, -- 消费积分
    status VARCHAR(20) DEFAULT 'completed' NOT NULL CHECK (status IN ('pending', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_exchange_records_user_id ON exchange_records(user_id);
CREATE INDEX idx_exchange_records_exchange_item_id ON exchange_records(exchange_item_id);
CREATE INDEX idx_exchange_records_exchange_creator_id ON exchange_records(exchange_creator_id);
CREATE INDEX idx_exchange_records_created_at ON exchange_records(created_at DESC);

-- ============================================
-- 10. 积分记录表 (points_records)
-- ============================================
CREATE TABLE points_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(10) NOT NULL CHECK (type IN ('earn', 'spend')), -- 类型：获取/消费
    amount INTEGER NOT NULL, -- 积分数量（整数）
    description TEXT NOT NULL,
    icon VARCHAR(50), -- 图标（emoji）
    source VARCHAR(50) NOT NULL, -- 来源：点餐/签到/签到抽奖/兑换
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX idx_points_records_user_id ON points_records(user_id);
CREATE INDEX idx_points_records_type ON points_records(type);
CREATE INDEX idx_points_records_created_at ON points_records(created_at DESC);

-- ============================================
-- 触发器：自动更新 updated_at 字段
-- ============================================

-- 创建更新时间戳函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 为需要的表创建触发器
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_foods_updated_at BEFORE UPDATE ON foods
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_exchange_items_updated_at BEFORE UPDATE ON exchange_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_anniversaries_updated_at BEFORE UPDATE ON anniversaries
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_period_records_updated_at BEFORE UPDATE ON period_records
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shake_foods_updated_at BEFORE UPDATE ON shake_foods
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 初始化数据：创建两个情侣用户
-- ============================================

-- 注意：密码需要加密，这里使用示例密码 "123456" 的加密形式
-- 实际应用中应该使用 bcrypt 或其他安全的加密方式

INSERT INTO users (username, nickname, avatar, password, points) VALUES
('boy', '小明', '👨', '$2b$10$Xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx', 0),
('girl', '小红', '👩', '$2b$10$Yyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyy', 0);

-- ============================================
-- 初始化数据：预设摇一摇美食库
-- ============================================

-- 早饭美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'boy'), '牛角包', '酥脆香甜，搭配咖啡', '🥐', ARRAY['breakfast'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'boy'), '三明治', '营养均衡，简单美味', '🥪', ARRAY['breakfast'], ARRAY['happy', 'tired']),
    ((SELECT id FROM users WHERE username = 'boy'), '燕麦粥', '温暖养胃，健康选择', '🥣', ARRAY['breakfast'], ARRAY['sad', 'tired']),
    ((SELECT id FROM users WHERE username = 'boy'), '煎蛋吐司', '经典早餐，能量满满', '🍳', ARRAY['breakfast'], ARRAY['hungry']),
    ((SELECT id FROM users WHERE username = 'boy'), '豆浆油条', '传统搭配，暖心暖胃', '🥤', ARRAY['breakfast'], ARRAY['happy', 'love']);

-- 中饭美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'boy'), '盖浇饭', '下饭神器，饱腹感强', '🍚', ARRAY['lunch'], ARRAY['hungry']),
    ((SELECT id FROM users WHERE username = 'boy'), '牛肉拉面', '汤浓面劲道，回味无穷', '🍜', ARRAY['lunch'], ARRAY['hungry', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '日式便当', '营养均衡，颜值在线', '🍱', ARRAY['lunch'], ARRAY['love', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '沙拉套餐', '清爽健康，减脂首选', '🥗', ARRAY['lunch'], ARRAY['sad', 'angry']),
    ((SELECT id FROM users WHERE username = 'boy'), '咖喱饭', '浓郁香辣，开胃下饭', '🍛', ARRAY['lunch'], ARRAY['hungry', 'angry']);

-- 下午茶美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'boy'), '拿铁咖啡', '香醇浓郁，提神醒脑', '☕', ARRAY['afternoon'], ARRAY['tired']),
    ((SELECT id FROM users WHERE username = 'boy'), '纸杯蛋糕', '甜蜜小确幸，治愈心情', '🧁', ARRAY['afternoon'], ARRAY['sad', 'love']),
    ((SELECT id FROM users WHERE username = 'boy'), '甜甜圈', '松软香甜，快乐加倍', '🍩', ARRAY['afternoon'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'boy'), '奶茶', '奶香浓郁，快乐源泉', '🥤', ARRAY['afternoon'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'boy'), '曲奇饼干', '酥脆可口，配茶最佳', '🍪', ARRAY['afternoon'], ARRAY['happy', 'love']);

-- 晚饭美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'boy'), '火锅', '热辣过瘾，聚餐首选', '🍲', ARRAY['dinner'], ARRAY['happy', 'love', 'angry']),
    ((SELECT id FROM users WHERE username = 'boy'), '意式披萨', '芝士浓郁，浪漫之选', '🍕', ARRAY['dinner'], ARRAY['love', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '汉堡套餐', '经典美味，满足感强', '🍔', ARRAY['dinner'], ARRAY['hungry', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '日式寿司', '新鲜精致，品质之选', '🍣', ARRAY['dinner'], ARRAY['love', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '炖菜', '温暖家常，营养丰富', '🥘', ARRAY['dinner'], ARRAY['sad', 'tired']);

-- 宵夜美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'boy'), '泡面', '简单方便，深夜慰藉', '🍜', ARRAY['latenight'], ARRAY['hungry', 'tired']),
    ((SELECT id FROM users WHERE username = 'boy'), '烧烤串', '香辣过瘾，夜宵必备', '🍢', ARRAY['latenight'], ARRAY['hungry', 'happy']),
    ((SELECT id FROM users WHERE username = 'boy'), '饺子', '热气腾腾，暖心暖胃', '🥟', ARRAY['latenight'], ARRAY['sad', 'tired']),
    ((SELECT id FROM users WHERE username = 'boy'), '冰淇淋', '清凉解腻，甜蜜暴击', '🍦', ARRAY['latenight'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'boy'), '爆米花', '酥脆可口，追剧必备', '🍿', ARRAY['latenight'], ARRAY['happy', 'love']);

-- 为girl用户也添加一些美食
INSERT INTO shake_foods (user_id, name, description, icon, time_categories, mood_categories) VALUES
    ((SELECT id FROM users WHERE username = 'girl'), '水果沙拉', '清爽解腻，健康美味', '🍇', ARRAY['breakfast', 'afternoon'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'girl'), '巧克力', '甜蜜治愈，心情愉悦', '🍫', ARRAY['afternoon', 'latenight'], ARRAY['sad', 'love']),
    ((SELECT id FROM users WHERE username = 'girl'), '蛋糕', '精致美味，庆祝首选', '🎂', ARRAY['afternoon', 'dinner'], ARRAY['happy', 'love']),
    ((SELECT id FROM users WHERE username = 'girl'), '酸奶', '酸甜可口，健康美味', '🥛', ARRAY['breakfast', 'afternoon'], ARRAY['tired', 'sad']),
    ((SELECT id FROM users WHERE username = 'girl'), '奶茶', '奶香浓郁，快乐加倍', '🧋', ARRAY['afternoon', 'latenight'], ARRAY['happy', 'love']);

-- ============================================
-- Row Level Security (RLS) 策略
-- ============================================

-- 启用RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE foods ENABLE ROW LEVEL SECURITY;
ALTER TABLE exchange_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE anniversaries ENABLE ROW LEVEL SECURITY;
ALTER TABLE period_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE checkin_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE shake_foods ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE exchange_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE points_records ENABLE ROW LEVEL SECURITY;

-- 注意：在实际应用中，需要根据具体的认证方式配置RLS策略
-- 这里只是示例，需要根据实际情况调整

-- ============================================
-- 说明
-- ============================================
-- 1. 密码加密：示例中的密码是占位符，实际应用中需要使用 bcrypt 等方式加密
-- 2. RLS策略：需要根据Supabase的认证方式配置具体的安全策略
-- 3. 初始化数据：可以根据实际需求调整预设数据
-- 4. 索引：已为常用查询字段创建索引，提高查询性能
-- 5. 触发器：自动更新 updated_at 字段