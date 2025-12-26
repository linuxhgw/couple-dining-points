<template>
  <view class="container">
    <view class="content">
      <text class="title">情侣点餐积分小程序</text>
      <text class="subtitle">框架已搭建完成</text>
      
      <view class="function-list">
        <view class="function-item" @click="goToPage('/pages/hello/hello')">
          <text class="function-icon">🍽️</text>
          <text class="function-name">点餐积分</text>
        </view>
        <view class="function-item" @click="goToPage('/pages/exercise/exercise')">
          <text class="function-icon">🏃</text>
          <text class="function-name">运动陪伴</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
const goToPage = (url: string) => {
  uni.navigateTo({
    url
  })
}
</script>

<style lang="scss" scoped>
.container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  padding: 40rpx;
  box-sizing: border-box;
}

.content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 40rpx;
}

.title {
  font-size: 48rpx;
  font-weight: bold;
  color: #333;
}

.subtitle {
  font-size: 32rpx;
  color: #999;
}

.function-list {
  display: flex;
  gap: 40rpx;
  margin-top: 40rpx;
}

.function-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 15rpx;
  padding: 40rpx 30rpx;
  background: linear-gradient(135deg, #fff5f8 0%, #fff 100%);
  border-radius: 20rpx;
  box-shadow: 0 4rpx 20rpx rgba(255, 107, 157, 0.15);
  transition: all 0.3s;
  min-width: 200rpx;
}

.function-item:active {
  transform: scale(0.95);
  box-shadow: 0 2rpx 10rpx rgba(255, 107, 157, 0.1);
}

.function-icon {
  font-size: 64rpx;
}

.function-name {
  font-size: 28rpx;
  color: #333;
  font-weight: 500;
}
</style>