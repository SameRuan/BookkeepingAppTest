import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';

// ==================== 请求体类型定义 ====================

/** 登录请求体 */
export interface LoginRequest {
  username: string;
  password: string;
}

/** 新增账单请求体 */
export interface AddBillRequest {
  text: string;
  name: string;
  price: number;
  isIncome: boolean;
  imageName: string;
  date: string;
}
/** 统一 API 响应结构 */
export interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

/** 登录返回数据 */
export interface LoginData {
  token: string;
  username: string;
}

/** 后端返回的单条账单 */
export interface BillDTO {
  id?: number;
  text: string;
  name: string;
  price: number;
  isIncome: number;
  date: string;
  imageName?: string;
  createTime?: string;
}

/** 新增账单返回数据 */
export interface AddBillData {
  id: number;
}

/** 分类占比 */
export interface RatioItem {
  name: string;
  ratio: number;
}

/** 统计返回数据 */
export interface StatisticsData {
  totalIncome: number;
  totalExpense: number;
  balance: number;
  expenseRatio: RatioItem[];
  incomeRatio: RatioItem[];
  count: number;
}

// ==================== HTTP 工具类 ====================

/**
 * ⚠️ 关键配置：后端地址
 * - 模拟器：10.0.2.2
 * - 真机：电脑局域网IP
 */
export const BASE_URL = 'http://10.0.2.2:5000';

export class HttpUtil {

  private static request<T>(url: string, method: http.RequestMethod, body?: object): Promise<ApiResponse<T>> {
    return new Promise((resolve, reject) => {
      const req = http.createHttp();
      const options: http.HttpRequestOptions = {
        method: method,
        header: { 'Content-Type': 'application/json' },
        connectTimeout: 10000,
        readTimeout: 10000
      };
      if (body !== undefined) {
        options.extraData = JSON.stringify(body);
      }
      req.request(BASE_URL + url, options, (err: BusinessError, data: http.HttpResponse) => {
        req.destroy();
        if (err) {
          console.error('HTTP请求失败:', JSON.stringify(err));
          reject(err);
          return;
        }
        try {
          const resultStr = data.result as string;
          const parsed = JSON.parse(resultStr) as ApiResponse<T>;
          resolve(parsed);
        } catch (e) {
          reject(new Error('响应解析失败'));
        }
      });
    });
  }

  /** GET请求 */
  static get<T>(url: string, params?: Record<string, string>): Promise<ApiResponse<T>> {
    let fullUrl = url;
    if (params !== undefined) {
      const keys: string[] = Object.keys(params);
      const parts: string[] = [];
      for (let i = 0; i < keys.length; i++) {
        const k = keys[i];
        const v = params[k];
        if (v !== undefined && v !== null && v !== '') {
          parts.push(`${encodeURIComponent(k)}=${encodeURIComponent(v)}`);
        }
      }
      if (parts.length > 0) {
        fullUrl += '?' + parts.join('&');
      }
    }
    return HttpUtil.request<T>(fullUrl, http.RequestMethod.GET);
  }

  /** POST请求 */
  static post<T>(url: string, body: object): Promise<ApiResponse<T>> {
    return HttpUtil.request<T>(url, http.RequestMethod.POST, body);
  }

  /** DELETE请求 */
  static delete<T>(url: string): Promise<ApiResponse<T>> {
    return HttpUtil.request<T>(url, http.RequestMethod.DELETE);
  }
}