/**
 * API 接口
 */

export interface ApiResponse<T = any> {
  code: number
  message: string
  data: T
}

// API 基础配置
const BASE_URL = 'https://api.example.com'

export { BASE_URL }