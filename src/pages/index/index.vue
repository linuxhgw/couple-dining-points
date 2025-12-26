<template>
  <view class="container">
    <view class="content">
      <text class="title">情侣点餐积分小程序</text>
      <text class="subtitle">框架已搭建完成</text>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue'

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
  gap: 20rpx;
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
</style>