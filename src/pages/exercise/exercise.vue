<template>
  <view class="container">
    <!-- 顶部统计卡片 -->
    <view class="stats-card">
      <view class="stat-item">
        <text class="stat-value">{{ totalMinutes }}</text>
        <text class="stat-label">总运动时长(分钟)</text>
      </view>
      <view class="stat-divider"></view>
      <view class="stat-item">
        <text class="stat-value">{{ todayMinutes }}</text>
        <text class="stat-label">今日运动(分钟)</text>
      </view>
      <view class="stat-divider"></view>
      <view class="stat-item">
        <text class="stat-value">{{ streakDays }}</text>
        <text class="stat-label">连续打卡(天)</text>
      </view>
    </view>

    <!-- 运动目标卡片 -->
    <view class="goal-card">
      <view class="goal-header">
        <text class="goal-title">今日目标</text>
        <text class="goal-progress">{{ todayMinutes }} / {{ dailyGoal }} 分钟</text>
      </view>
      <view class="progress-bar">
        <view class="progress-fill" :style="{ width: progressPercent + '%' }"></view>
      </view>
      <view class="goal-tips">
        <text v-if="progressPercent >= 100" class="tips-success">🎉 今日目标已达成！</text>
        <text v-else class="tips-normal">还差 {{ dailyGoal - todayMinutes }} 分钟完成目标</text>
      </view>
    </view>

    <!-- 快速记录 -->
    <view class="quick-record">
      <text class="section-title">快速记录</text>
      <view class="record-buttons">
        <view class="record-btn" v-for="item in quickTypes" :key="item.type" @click="quickRecord(item)">
          <text class="btn-icon">{{ item.icon }}</text>
          <text class="btn-text">{{ item.name }}</text>
          <text class="btn-minutes">{{ item.minutes }}分钟</text>
        </view>
      </view>
    </view>

    <!-- 运动列表 -->
    <view class="exercise-list">
      <view class="list-header">
        <text class="section-title">运动记录</text>
        <text class="add-btn" @click="showAddModal = true">+ 添加</text>
      </view>
      <view class="list-content">
        <view class="empty-tip" v-if="exerciseList.length === 0">
          <text>暂无运动记录，开始一起运动吧！</text>
        </view>
        <view class="exercise-item" v-for="(item, index) in exerciseList" :key="index">
          <view class="item-left">
            <text class="item-icon">{{ item.icon }}</text>
            <view class="item-info">
              <text class="item-name">{{ item.name }}</text>
              <text class="item-time">{{ item.date }}</text>
            </view>
          </view>
          <view class="item-right">
            <text class="item-minutes">{{ item.minutes }}分钟</text>
            <text class="item-delete" @click="deleteRecord(index)">删除</text>
          </view>
        </view>
      </view>
    </view>

    <!-- 添加记录弹窗 -->
    <view class="modal" v-if="showAddModal" @click="showAddModal = false">
      <view class="modal-content" @click.stop>
        <view class="modal-header">
          <text class="modal-title">添加运动记录</text>
          <text class="modal-close" @click="showAddModal = false">×</text>
        </view>
        <view class="modal-body">
          <view class="form-item">
            <text class="form-label">运动类型</text>
            <picker mode="selector" :range="exerciseTypes" @change="onTypeChange">
              <view class="picker-value">{{ selectedType || '请选择' }}</view>
            </picker>
          </view>
          <view class="form-item">
            <text class="form-label">运动时长(分钟)</text>
            <input class="form-input" type="number" v-model="inputMinutes" placeholder="请输入时长" />
          </view>
        </view>
        <view class="modal-footer">
          <button class="btn-cancel" @click="showAddModal = false">取消</button>
          <button class="btn-confirm" @click="addRecord">确定</button>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'

interface ExerciseRecord {
  name: string
  icon: string
  minutes: number
  date: string
}

const dailyGoal = ref(30)
const todayMinutes = ref(0)
const totalMinutes = ref(0)
const streakDays = ref(0)
const exerciseList = ref<ExerciseRecord[]>([])
const showAddModal = ref(false)
const selectedType = ref('')
const inputMinutes = ref('')

const quickTypes = [
  { type: 'walk', name: '散步', icon: '🚶', minutes: 15 },
  { type: 'run', name: '跑步', icon: '🏃', minutes: 30 },
  { type: 'yoga', name: '瑜伽', icon: '🧘', minutes: 20 },
  { type: 'cycle', name: '骑行', icon: '🚴', minutes: 25 }
]

const exerciseTypes = ['散步', '跑步', '瑜伽', '骑行', '游泳', '健身', '跳绳', '其他']

const progressPercent = computed(() => {
  if (dailyGoal.value === 0) return 0
  return Math.min((todayMinutes.value / dailyGoal.value) * 100, 100)
})

const getIconByName = (name: string): string => {
  const iconMap: Record<string, string> = {
    '散步': '🚶',
    '跑步': '🏃',
    '瑜伽': '🧘',
    '骑行': '🚴',
    '游泳': '🏊',
    '健身': '💪',
    '跳绳': '⏱️',
    '其他': '🎯'
  }
  return iconMap[name] || '🎯'
}

const onTypeChange = (e: any) => {
  selectedType.value = exerciseTypes[e.detail.value]
}

const quickRecord = (item: any) => {
  const now = new Date()
  const dateStr = `${now.getMonth() + 1}月${now.getDate()}日 ${now.getHours()}:${String(now.getMinutes()).padStart(2, '0')}`
  
  exerciseList.value.unshift({
    name: item.name,
    icon: item.icon,
    minutes: item.minutes,
    date: dateStr
  })
  
  updateStats()
  uni.showToast({
    title: `已记录${item.name}${item.minutes}分钟`,
    icon: 'success'
  })
}

const addRecord = () => {
  if (!selectedType.value) {
    uni.showToast({
      title: '请选择运动类型',
      icon: 'none'
    })
    return
  }
  
  const minutes = parseInt(inputMinutes.value)
  if (!minutes || minutes <= 0) {
    uni.showToast({
      title: '请输入有效的运动时长',
      icon: 'none'
    })
    return
  }
  
  const now = new Date()
  const dateStr = `${now.getMonth() + 1}月${now.getDate()}日 ${now.getHours()}:${String(now.getMinutes()).padStart(2, '0')}`
  
  exerciseList.value.unshift({
    name: selectedType.value,
    icon: getIconByName(selectedType.value),
    minutes: minutes,
    date: dateStr
  })
  
  updateStats()
  showAddModal.value = false
  selectedType.value = ''
  inputMinutes.value = ''
  
  uni.showToast({
    title: '添加成功',
    icon: 'success'
  })
}

const deleteRecord = (index: number) => {
  uni.showModal({
    title: '提示',
    content: '确定删除这条记录吗？',
    success: (res) => {
      if (res.confirm) {
        exerciseList.value.splice(index, 1)
        updateStats()
        uni.showToast({
          title: '已删除',
          icon: 'success'
        })
      }
    }
  })
}

const updateStats = () => {
  todayMinutes.value = exerciseList.value.reduce((sum, item) => sum + item.minutes, 0)
  totalMinutes.value = exerciseList.value.reduce((sum, item) => sum + item.minutes, 0)
  streakDays.value = exerciseList.value.length > 0 ? 5 : 0
}

onMounted(() => {
  updateStats()
})
</script>

<style lang="scss" scoped>
.container {
  min-height: 100vh;
  background-color: #f5f5f5;
  padding: 20rpx;
  box-sizing: border-box;
}

.stats-card {
  background: linear-gradient(135deg, #ff6b9d 0%, #ff8a80 100%);
  border-radius: 20rpx;
  padding: 40rpx;
  display: flex;
  justify-content: space-around;
  align-items: center;
  margin-bottom: 20rpx;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10rpx;
}

.stat-value {
  font-size: 48rpx;
  font-weight: bold;
  color: #fff;
}

.stat-label {
  font-size: 24rpx;
  color: rgba(255, 255, 255, 0.9);
}

.stat-divider {
  width: 2rpx;
  height: 80rpx;
  background-color: rgba(255, 255, 255, 0.3);
}

.goal-card {
  background-color: #fff;
  border-radius: 20rpx;
  padding: 30rpx;
  margin-bottom: 20rpx;
}

.goal-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20rpx;
}

.goal-title {
  font-size: 32rpx;
  font-weight: bold;
  color: #333;
}

.goal-progress {
  font-size: 28rpx;
  color: #ff6b9d;
}

.progress-bar {
  height: 20rpx;
  background-color: #f0f0f0;
  border-radius: 10rpx;
  overflow: hidden;
  margin-bottom: 15rpx;
}

.progress-fill {
  height: 100%;
  background: linear-gradient(90deg, #ff6b9d 0%, #ff8a80 100%);
  border-radius: 10rpx;
  transition: width 0.3s;
}

.goal-tips {
  text-align: center;
}

.tips-success {
  font-size: 28rpx;
  color: #4caf50;
  font-weight: bold;
}

.tips-normal {
  font-size: 28rpx;
  color: #999;
}

.quick-record {
  background-color: #fff;
  border-radius: 20rpx;
  padding: 30rpx;
  margin-bottom: 20rpx;
}

.section-title {
  font-size: 32rpx;
  font-weight: bold;
  color: #333;
  margin-bottom: 20rpx;
  display: block;
}

.record-buttons {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20rpx;
}

.record-btn {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10rpx;
  padding: 20rpx 10rpx;
  background-color: #f8f8f8;
  border-radius: 15rpx;
  transition: all 0.3s;
}

.record-btn:active {
  background-color: #ffe4ec;
  transform: scale(0.95);
}

.btn-icon {
  font-size: 48rpx;
}

.btn-text {
  font-size: 26rpx;
  color: #333;
}

.btn-minutes {
  font-size: 22rpx;
  color: #999;
}

.exercise-list {
  background-color: #fff;
  border-radius: 20rpx;
  padding: 30rpx;
}

.list-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20rpx;
}

.add-btn {
  font-size: 28rpx;
  color: #ff6b9d;
  font-weight: bold;
}

.list-content {
  min-height: 200rpx;
}

.empty-tip {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 200rpx;
  color: #999;
  font-size: 28rpx;
}

.exercise-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 25rpx 0;
  border-bottom: 1rpx solid #f0f0f0;
}

.exercise-item:last-child {
  border-bottom: none;
}

.item-left {
  display: flex;
  align-items: center;
  gap: 20rpx;
}

.item-icon {
  font-size: 48rpx;
}

.item-info {
  display: flex;
  flex-direction: column;
  gap: 8rpx;
}

.item-name {
  font-size: 30rpx;
  color: #333;
  font-weight: 500;
}

.item-time {
  font-size: 24rpx;
  color: #999;
}

.item-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 8rpx;
}

.item-minutes {
  font-size: 32rpx;
  color: #ff6b9d;
  font-weight: bold;
}

.item-delete {
  font-size: 24rpx;
  color: #999;
}

.modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 999;
}

.modal-content {
  background-color: #fff;
  border-radius: 20rpx;
  width: 80%;
  max-width: 600rpx;
  overflow: hidden;
}

.modal-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 30rpx;
  border-bottom: 1rpx solid #f0f0f0;
}

.modal-title {
  font-size: 32rpx;
  font-weight: bold;
  color: #333;
}

.modal-close {
  font-size: 48rpx;
  color: #999;
  line-height: 1;
}

.modal-body {
  padding: 30rpx;
}

.form-item {
  margin-bottom: 30rpx;
}

.form-label {
  display: block;
  font-size: 28rpx;
  color: #333;
  margin-bottom: 15rpx;
}

.picker-value,
.form-input {
  width: 100%;
  height: 80rpx;
  border: 1rpx solid #e0e0e0;
  border-radius: 10rpx;
  padding: 0 20rpx;
  font-size: 28rpx;
  color: #333;
  box-sizing: border-box;
}

.modal-footer {
  display: flex;
  border-top: 1rpx solid #f0f0f0;
}

.btn-cancel,
.btn-confirm {
  flex: 1;
  height: 90rpx;
  line-height: 90rpx;
  text-align: center;
  font-size: 30rpx;
  border: none;
  background: none;
}

.btn-cancel {
  color: #999;
  border-right: 1rpx solid #f0f0f0;
}

.btn-confirm {
  color: #ff6b9d;
  font-weight: bold;
}
</style>