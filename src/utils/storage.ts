/**
 * 本地存储工具类
 */

export const storage = {
  /**
   * 设置存储
   */
  set(key: string, value: any) {
    try {
      uni.setStorageSync(key, JSON.stringify(value))
    } catch (e) {
      console.error('存储失败', e)
    }
  },

  /**
   * 获取存储
   */
  get<T = any>(key: string): T | null {
    try {
      const value = uni.getStorageSync(key)
      return value ? JSON.parse(value) : null
    } catch (e) {
      console.error('获取失败', e)
      return null
    }
  },

  /**
   * 删除存储
   */
  remove(key: string) {
    try {
      uni.removeStorageSync(key)
    } catch (e) {
      console.error('删除失败', e)
    }
  },

  /**
   * 清空存储
   */
  clear() {
    try {
      uni.clearStorageSync()
    } catch (e) {
      console.error('清空失败', e)
    }
  }
}

export default storage