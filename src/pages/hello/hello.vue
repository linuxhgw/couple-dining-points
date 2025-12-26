<template>
  <view class="hello-container">
    <text class="hello-text">Hello</text>
  </view>
</template>

<script setup lang="ts">
// Hello 页面
</script>

<style lang="scss" scoped>
.hello-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
}

.hello-text {
  font-size: 48rpx;
  font-weight: bold;
  color: #333;
}
</style>
