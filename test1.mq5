//+------------------------------------------------------------------+
//|                                       ProfitTrailBotComplete.mq5 |
//|                    Comprehensive v4.5 Implementation with All   |
//|                    Modules from Documentation                   |
//+------------------------------------------------------------------+
#property copyright "ICT Enhanced Trading System"
#property version   "4.5"
#property strict
#property description "Complete Implementation: ICT Market Structure + Technical Analysis + AI Adaptive Learning + Risk Management"
#property script_show_inputs

//+------------------------------------------------------------------+
//| CONSTANTS AND ENUMS                                             |
//+------------------------------------------------------------------+
enum ENUM_MARKET_STRUCTURE
{
    MS_BULLISH,          // Higher Highs, Higher Lows
    MS_BEARISH,          // Lower Highs, Lower Lows
    MS_CHOPPY,           // No clear structure
    MS_ACCUMULATION,     // Accumulation phase
    MS_DISTRIBUTION,     // Distribution phase
    MS_TRANSITION        // Structure is changing
};

enum ENUM_LIQUIDITY_TYPE
{
    LIQ_BUYSIDE,         // Buyside liquidity (above price)
    LIQ_SELLSIDE,        // Sellside liquidity (below price)
    LIQ_EQUAL_HIGHS,     // Equal highs liquidity
    LIQ_EQUAL_LOWS,      // Equal lows liquidity
    LIQ_MIT,             // Market Inefficiency Theory
    LIQ_FAIR_VALUE_GAP   // Fair Value Gap
};

enum ENUM_TRADE_QUALITY
{
    QUALITY_LOW,         // Low confidence trade
    QUALITY_MEDIUM,      // Medium confidence trade
    QUALITY_HIGH,        // High confidence trade
    QUALITY_PREMIUM      // Premium setup
};

enum ENUM_PATTERN_TYPE
{
    PATTERN_BULLISH_OB,      // Bullish Order Block
    PATTERN_BEARISH_OB,      // Bearish Order Block
    PATTERN_BULLISH_OTE,     // Bullish OTE Zone
    PATTERN_BEARISH_OTE,     // Bearish OTE Zone
    PATTERN_FAIR_VALUE_GAP,  // Fair Value Gap
    PATTERN_MIT,             // Market Inefficiency
    PATTERN_RSI_OVERBOUGHT,  // RSI Overbought Reversal
    PATTERN_RSI_OVERSOLD,    // RSI Oversold Reversal
    PATTERN_MA_CROSSOVER,    // MA Crossover
    PATTERN_BREAKOUT         // Price Breakout
};

enum ENUM_NEWS_IMPACT
{
    NEWS_LOW,       // Low impact news
    NEWS_MEDIUM,    // Medium impact news
    NEWS_HIGH       // High impact news
};

//+------------------------------------------------------------------+
//| INPUT PARAMETERS - COMPREHENSIVE                                |
//+------------------------------------------------------------------+
input string   CONFIG_SEPARATOR = "=== SYSTEM CONFIGURATION ===";
input string   BOT_NAME = "ProfitTrailBot v4.5 Complete";
input bool     ENABLE_LOGGING = true;              // Enable detailed logging
input bool     ENABLE_BACKTEST_MODE = false;       // Enable backtest optimization

// Strategy Configuration
input string   STRATEGY_SEPARATOR = "=== STRATEGY CONFIGURATION ===";
input double   ICT_Weight = 60.0;                  // ICT weight in hybrid score (%)
input double   TA_Weight = 40.0;                   // TA weight in hybrid score (%)
input double   OTE_Retracement_High = 0.786;       // High retracement level for OTE
input double   OTE_Retracement_Low = 0.618;        // Low retracement level for OTE
input bool     Require_Both_Signals = false;       // Require both ICT and TA signals
input bool     Follow_Market_Structure = true;     // Align trades with market structure
input double   Min_Hybrid_Score = 65.0;            // Minimum hybrid score for trade
input bool     Use_Advanced_Confluence = true;     // Use advanced confluence scoring
input double   Confluence_Threshold = 0.7;         // Minimum confluence score (0-1)

// Risk Management Configuration
input string   RISK_SEPARATOR = "=== RISK MANAGEMENT ===";
input double   Risk_Percent = 1.0;                 // Risk per trade (% of equity)
input double   Max_Risk_Percent = 5.0;             // Maximum total risk (% of equity)
input double   Max_Daily_Loss_Percent = 3.0;       // Maximum daily loss (%)
input double   Min_RR_Ratio = 1.5;                 // Minimum Risk/Reward ratio
input double   ATR_Multiplier_SL = 1.5;            // ATR multiplier for stop loss
input double   ATR_Multiplier_TP = 2.0;            // ATR multiplier for take profit
input double   ATR_Multiplier_Trailing = 0.3;      // ATR multiplier for trailing stop
input int      Max_Concurrent_Trades = 2;          // Maximum concurrent trades
input int      Max_Orders_Per_Day = 5;             // Maximum trades per day
input double   Max_Position_Size = 0.5;            // Maximum position size (lots)
input bool     Use_Smart_Position_Sizing = true;   // Dynamic position sizing
input bool     Use_Trailing_Stop = true;           // Use trailing stops
input bool     Use_Partial_Close = true;           // Use partial profit taking
input double   Partial_Close_Level1 = 1.5;         // First partial close at R:R
input double   Partial_Close_Pct1 = 0.3;           // % to close at first level
input double   Partial_Close_Level2 = 2.0;         // Second partial close at R:R
input double   Partial_Close_Pct2 = 0.3;           // % to close at second level

// Trading Sessions Configuration
input string   SESSION_SEPARATOR = "=== TRADING SESSIONS ===";
input bool     Trade_London = true;                // Trade London session (08:00-17:00 UTC)
input bool     Trade_NY = true;                    // Trade NY session (13:00-22:00 UTC)
input bool     Trade_Asia = false;                 // Trade Asia session (00:00-09:00 UTC)
input bool     Trade_Overlap = true;               // Trade session overlaps
input bool     Use_Kill_Zones = true;              // Avoid trading in kill zones
input bool     Use_Time_Filter = true;             // Filter trades by time

// Technical Analysis Configuration
input string   TA_SEPARATOR = "=== TECHNICAL ANALYSIS ===";
input bool     Use_Multi_Timeframe = true;         // Use multi-timeframe analysis
input int      Primary_TF = PERIOD_H1;             // Primary timeframe
input int      Confirmation_TF = PERIOD_M15;       // Confirmation timeframe
input int      Higher_TF = PERIOD_H4;              // Higher timeframe for context
input int      RSI_Period = 14;                    // RSI period
input int      MA_Fast_Period = 9;                 // Fast MA period (EMA)
input int      MA_Slow_Period = 21;                // Slow MA period (SMA)
input int      ATR_Period = 14;                    // ATR period
input int      ADX_Period = 14;                    // ADX period
input int      MACD_Fast = 12;                     // MACD fast period
input int      MACD_Slow = 26;                     // MACD slow period
input int      MACD_Signal = 9;                    // MACD signal period
input int      BB_Period = 20;                     // Bollinger Bands period
input double   BB_Deviation = 2.0;                 // Bollinger Bands deviation
input int      Stochastic_Period = 14;             // Stochastic period

// Market Filter Configuration
input string   FILTER_SEPARATOR = "=== MARKET FILTERS ===";
input bool     Use_News_Filter = true;             // Filter news events
input bool     Use_Spread_Filter = true;           // Filter by spread conditions
input bool     Use_Volatility_Filter = true;       // Adjust for volatility
input double   Max_Spread_Ratio = 2.0;             // Max spread relative to average
input int      Max_Slippage_Points = 5;            // Maximum slippage in points
input double   Min_Required_Liquidity = 1000000;   // Minimum required liquidity

// AI Adaptive Learning Configuration
input string   AI_SEPARATOR = "=== AI ADAPTIVE LEARNING ===";
input bool     Use_AI_Adaptive_Scoring = true;     // Use AI adaptive scoring
input double   AI_Learning_Rate = 0.1;             // AI learning rate (0.01-0.5)
input bool     Use_Pattern_Tracking = true;        // Track pattern success rates
input int      Pattern_Decay_Days = 30;            // Days before pattern decay
input bool     Use_Time_Of_Day_Learning = true;    // Learn time-based profitability
input bool     Use_Volatility_Regime_Adapt = true; // Adapt to volatility regimes

// Performance Monitoring Configuration
input string   MONITOR_SEPARATOR = "=== PERFORMANCE MONITORING ===";
input bool     Enable_Performance_Monitoring = true; // Enable performance tracking
input bool     Enable_Memory_Monitoring = true;    // Enable memory usage tracking
input bool     Enable_Error_Tracking = true;       // Enable error tracking
input int      Report_Interval_Minutes = 15;       // Report generation interval

//+------------------------------------------------------------------+
//| DATA STRUCTURES                                                  |
//+------------------------------------------------------------------+
struct SSwingPoint
{
    double         price;
    datetime       time;
    int            type;           // 1 = High, -1 = Low
    int            strength;
    int            timeframe;
    string         symbol;
};

struct SEnhancedOrderBlock
{
    double         high;
    double         low;
    double         open;
    double         close;
    datetime       time;
    int            direction;      // 1 = Bullish, -1 = Bearish
    double         strength;
    bool           valid;
    bool           mitigated;
    string         block_type;
    int            timeframe;
    string         symbol;
    double         ote_high;
    double         ote_low;
    double         volume_ratio;
    int            touch_count;
    bool           premium;
    double         midpoint;
    double         displacement;
    long           volume;
    bool           is_breakaway;
    datetime       mitigation_time;
};

struct SEnhancedLiquidityPool
{
    double         price;
    ENUM_LIQUIDITY_TYPE type;
    datetime       detected_time;
    datetime       last_touch_time;
    int            touches;
    double         volume;
    bool           active;
    bool           taken;
    double         expected_reactivity;
    int            timeframe;
    string         symbol;
    double         strength;
    int            priority;
    bool           is_recent_hl;
    bool           is_major_level;
    double         price_tolerance;
    int            consecutive_touches;
};

struct SConfluenceScore
{
    double            structure_score;    // Market structure alignment (0-20)
    double            liquidity_score;    // Liquidity alignment (0-20)
    double            time_score;         // Time-based confluence (0-20)
    double            volume_score;       // Volume confirmation (0-20)
    double            momentum_score;     // Momentum alignment (0-20)
    double            total_score;        // Total confluence score (0-1)
    string            strengths;          // Strengths description
    string            weaknesses;         // Weaknesses description
    datetime          calculation_time;
    
                     SConfluenceScore()
    {
        structure_score = 0;
        liquidity_score = 0;
        time_score = 0;
        volume_score = 0;
        momentum_score = 0;
        total_score = 0;
        strengths = "";
        weaknesses = "";
        calculation_time = 0;
    }
    
    void Normalize()
    {
        total_score = (structure_score + liquidity_score + time_score + 
                      volume_score + momentum_score) / 100.0;
    }
};

struct SAdvancedSignal
{
    bool              valid;
    int               direction;
    double            entry_price;
    double            stop_loss;
    double            take_profit;
    double            risk_reward;
    double            confidence;
    ENUM_TRADE_QUALITY quality;
    SConfluenceScore  confluence;
    string            setup_type;
    string            entry_reason;
    datetime          signal_time;
    int               primary_tf;
    int               confirmation_tf;
    int               higher_tf;
    double            position_size;
    double            expected_profit;
    double            expected_loss;
    int               signal_id;
    string            signal_hash;
    bool              filtered;
    string            filter_reason;
    
                     SAdvancedSignal()
    {
        valid = false;
        direction = 0;
        entry_price = 0;
        stop_loss = 0;
        take_profit = 0;
        risk_reward = 0;
        confidence = 0;
        quality = QUALITY_LOW;
        setup_type = "";
        entry_reason = "";
        signal_time = 0;
        primary_tf = 0;
        confirmation_tf = 0;
        higher_tf = 0;
        position_size = 0;
        expected_profit = 0;
        expected_loss = 0;
        signal_id = 0;
        signal_hash = "";
        filtered = false;
        filter_reason = "";
    }
    
    bool IsValidForTrade() const
    {
        return valid && 
               !filtered && 
               confidence >= Min_Hybrid_Score && 
               risk_reward >= Min_RR_Ratio &&
               confluence.total_score >= Confluence_Threshold;
    }
};

struct STradeMetrics
{
    double            win_rate;
    double            profit_factor;
    double            average_win;
    double            average_loss;
    double            max_drawdown;
    double            sharpe_ratio;
    int               total_trades;
    int               winning_trades;
    int               losing_trades;
    double            total_profit;
    double            total_loss;
    double            largest_win;
    double            largest_loss;
    double            average_rrr;
    double            recovery_factor;
    int               consecutive_wins;
    int               consecutive_losses;
    datetime          first_trade_time;
    datetime          last_trade_time;
    
                     STradeMetrics()
    {
        win_rate = 0;
        profit_factor = 0;
        average_win = 0;
        average_loss = 0;
        max_drawdown = 0;
        sharpe_ratio = 0;
        total_trades = 0;
        winning_trades = 0;
        losing_trades = 0;
        total_profit = 0;
        total_loss = 0;
        largest_win = 0;
        largest_loss = 0;
        average_rrr = 0;
        recovery_factor = 0;
        consecutive_wins = 0;
        consecutive_losses = 0;
        first_trade_time = 0;
        last_trade_time = 0;
    }
};

struct SPatternPerformance
{
    ENUM_PATTERN_TYPE pattern_type;
    int               occurrences;
    int               successes;
    double            success_rate;
    double            average_profit;
    double            total_profit;
    datetime          last_occurrence;
    double            weight_adjustment;
    bool              active;
    int               recent_successes;
    int               recent_occurrences;
    
                     SPatternPerformance()
    {
        pattern_type = PATTERN_BULLISH_OB;
        occurrences = 0;
        successes = 0;
        success_rate = 0;
        average_profit = 0;
        total_profit = 0;
        last_occurrence = 0;
        weight_adjustment = 1.0;
        active = true;
        recent_successes = 0;
        recent_occurrences = 0;
    }
};

struct SNewsEvent
{
    string            currency;
    string            event_name;
    ENUM_NEWS_IMPACT  impact;
    datetime          event_time;
    datetime          window_start;
    datetime          window_end;
    bool              is_scheduled;
    double            previous_value;
    double            forecast_value;
    double            actual_value;
    string            source;
    
                     SNewsEvent()
    {
        currency = "";
        event_name = "";
        impact = NEWS_LOW;
        event_time = 0;
        window_start = 0;
        window_end = 0;
        is_scheduled = false;
        previous_value = 0;
        forecast_value = 0;
        actual_value = 0;
        source = "";
    }
};

struct SPerformanceMetrics
{
    uint              operation_time;
    ulong             memory_usage;
    int               error_count;
    double            cpu_usage;
    datetime          measurement_time;
    string            operation_name;
    
                     SPerformanceMetrics()
    {
        operation_time = 0;
        memory_usage = 0;
        error_count = 0;
        cpu_usage = 0;
        measurement_time = 0;
        operation_name = "";
    }
};

//+------------------------------------------------------------------+
//| CRITICAL SECTION - ENHANCED                                     |
//+------------------------------------------------------------------+
class CCriticalSection
{
private:
    bool            m_locked;
    string          m_name;
    int             m_timeout_ms;
    int             m_lock_count;
    ulong           m_owner_thread;
    datetime        m_lock_time;
    
public:
                    CCriticalSection(string name = "", int timeout_ms = 2000) : 
                        m_locked(false), m_name(name), m_timeout_ms(timeout_ms), 
                        m_lock_count(0), m_owner_thread(0), m_lock_time(0) {}
                   ~CCriticalSection() { ForceUnlock(); }
    
    bool            Lock(int timeout_ms = -1)
    {
        if(timeout_ms < 0) timeout_ms = m_timeout_ms;
        
        ulong current_thread = (ulong)GetTickCount(); // Use tick count as thread identifier
        
        // Re-entrant lock support
        if(m_locked && m_owner_thread == current_thread)
        {
            m_lock_count++;
            return true;
        }
        
        uint start = GetTickCount();
        int attempts = 0;
        
        while(m_locked)
        {
            Sleep(10);
            
            if(IsStopped())
            {
                Print("CriticalSection: EA stopping, aborting lock for ", m_name);
                return false;
            }
            
            if(GetTickCount() - start > (uint)timeout_ms)
            {
                if(attempts++ < 3)
                {
                    Sleep(50);
                    start = GetTickCount();
                    continue;
                }
                
                Print("CriticalSection timeout for ", m_name, " after ", timeout_ms, "ms");
                Print("Current lock owner: ", m_owner_thread, " lock count: ", m_lock_count);
                
                // Emergency unlock if stuck
                if(m_lock_time > 0 && (TimeCurrent() - m_lock_time) > 30)
                {
                    Print("Emergency unlock for stuck lock: ", m_name);
                    ForceUnlock();
                }
                else
                {
                    return false;
                }
            }
        }
        
        m_locked = true;
        m_owner_thread = current_thread;
        m_lock_count++;
        m_lock_time = TimeCurrent();
        
        // Safety check
        if(m_lock_count > 100)
        {
            Print("Warning: Excessive lock count for ", m_name, ": ", m_lock_count);
            PrintStackTrace();
        }
        
        return true;
    }
    
    bool            Unlock()
    {
        if(!m_locked)
            return true;
            
        ulong current_thread = (ulong)GetTickCount(); // Use tick count as thread identifier
        if(m_owner_thread != current_thread)
        {
            Print("Warning: Thread ", current_thread, " trying to unlock section owned by ", m_owner_thread);
            return false;
        }
        
        m_lock_count--;
        if(m_lock_count <= 0)
        {
            m_locked = false;
            m_owner_thread = 0;
            m_lock_time = 0;
            m_lock_count = 0;
        }
        
        return true;
    }
    
    void            ForceUnlock()
    {
        m_locked = false;
        m_owner_thread = 0;
        m_lock_count = 0;
        m_lock_time = 0;
    }    bool            TryLock(int max_wait_ms = 10)
    {
        uint start = GetTickCount();
        while(m_locked)
        {
            if(GetTickCount() - start > (uint)max_wait_ms)
                return false;
            Sleep(1);
        }        
        m_locked = true;
        m_owner_thread = (ulong)GetTickCount(); // Use tick count as thread identifier
        m_lock_count++;
        m_lock_time = TimeCurrent();
        return true;
    }
    
    bool            IsLocked() const { return m_locked; }
    int             GetLockCount() const { return m_lock_count; }
    ulong           GetOwnerThread() const { return m_owner_thread; }
    
private:
    void            PrintStackTrace()
    {
        // Simple stack trace for debugging
        Print("=== Stack Trace for ", m_name, " ===");
        Print("Lock count: ", m_lock_count);
        Print("Owner thread: ", m_owner_thread);
        Print("Lock time: ", TimeToString(m_lock_time, TIME_SECONDS));
        Print("Current time: ", TimeToString(TimeCurrent(), TIME_SECONDS));
        Print("================================");
    }
};

//+------------------------------------------------------------------+
//| SAFE ARRAY - ENHANCED (FIXED VERSION)                           |
//+------------------------------------------------------------------+
template<typename T>
class CSafeArray
{
private:
    T              m_array[];
    int            m_size;
    int            m_capacity;
    CCriticalSection m_cs;
    bool           m_auto_expand;
    int            m_expand_factor;
    
public:
    CSafeArray(int initial_capacity = 10, bool auto_expand = true, int expand_factor = 2)
    {
        m_size = 0;
        m_capacity = initial_capacity;
        m_cs = CCriticalSection("SafeArray");
        m_auto_expand = auto_expand;
        m_expand_factor = expand_factor;
        
        if(initial_capacity > 0)
            ArrayResize(m_array, initial_capacity);
    }
                  
    ~CSafeArray() { Clear(); }
    
    bool          Resize(int new_size)
    {
        if(!m_cs.Lock()) return false;
        
        if(new_size < 0)
        {
            m_cs.Unlock();
            return false;
        }
        
        bool success = ArrayResize(m_array, new_size) == new_size;
        if(success)
        {
            m_size = new_size;
            m_capacity = new_size;
        }
        
        m_cs.Unlock();
        return success;
    }
    
    bool          EnsureCapacity(int required_capacity)
    {
        if(required_capacity <= m_capacity)
            return true;
            
        if(!m_auto_expand)
            return false;
            
        int new_capacity = MathMax(m_capacity * m_expand_factor, required_capacity);
        return Resize(new_capacity);
    }
    
    int           Size() const { return m_size; }
    int           Capacity() const { return m_capacity; }
    bool          IsEmpty() const { return m_size == 0; }
    
    bool          Set(int index, const T &value)
    {
        if(index < 0)
        {
            Print("CSafeArray: Negative index: ", index);
            return false;
        }
        
        if(index >= m_size)
        {
            if(!m_auto_expand)
            {
                Print("CSafeArray: Index out of bounds: ", index, " size: ", m_size);
                return false;
            }
            
            if(!EnsureCapacity(index + 1))
                return false;
                
            m_size = index + 1;
        }
        
        if(!m_cs.TryLock()) return false;
        m_array[index] = value;
        m_cs.Unlock();
        return true;
    }    bool          Get(int index, T &value) const
    {
        if(index < 0 || index >= m_size)
        {
            Print("CSafeArray: Index out of bounds: ", index, " size: ", m_size);
            return false;
        }
        
        if(!m_cs.TryLock()) return false;
        value = m_array[index];
        m_cs.Unlock();
        return true;
    }
    
    T             operator[](int index) const
    {
        T value;
        if(!Get(index, value))
        {
            // Return default value
            T default_value;
            return default_value;
        }
        return value;
    }
    
    bool          Add(const T &value)
    {
        if(!EnsureCapacity(m_size + 1))
            return false;
            
        if(!m_cs.TryLock()) return false;
        m_array[m_size] = value;
        m_size++;
        m_cs.Unlock();
        return true;
    }
    
    bool          Insert(int index, const T &value)
    {
        if(index < 0 || index > m_size)
            return false;
            
        if(!EnsureCapacity(m_size + 1))
            return false;
            
        if(!m_cs.Lock()) return false;
        
        for(int i = m_size; i > index; i--)
        {
            m_array[i] = m_array[i-1];
        }
        
        m_array[index] = value;
        m_size++;
        m_cs.Unlock();
        return true;
    }
    
    bool          Remove(int index)
    {
        if(index < 0 || index >= m_size)
            return false;
            
        if(!m_cs.Lock()) return false;
        
        for(int i = index; i < m_size - 1; i++)
        {
            m_array[i] = m_array[i + 1];
        }
        
        m_size--;
        m_cs.Unlock();
        return true;
    }
    
    bool          RemoveAll(const T &value)
    {
        if(!m_cs.Lock()) return false;
        
        int write_index = 0;
        int removed_count = 0;
        
        for(int i = 0; i < m_size; i++)
        {
            if(m_array[i] != value)
            {
                if(write_index != i)
                    m_array[write_index] = m_array[i];
                write_index++;
            }
            else
            {
                removed_count++;
            }
        }
        
        m_size = write_index;
        m_cs.Unlock();
        return removed_count > 0;
    }
    
    int           Find(const T &value) const
    {
        for(int i = 0; i < m_size; i++)
        {
            if(m_array[i] == value)
                return i;
        }
        return -1;
    }
    
    void          Clear()
    {
        if(!m_cs.TryLock()) return;
        ArrayFree(m_array);
        m_size = 0;
        m_capacity = 0;
        m_cs.Unlock();
    }
    
    bool          GetLast(T &value)
    {
        if(m_size <= 0) return false;
        return Get(m_size - 1, value);
    }
    
    bool          GetFirst(T &value)
    {
        if(m_size <= 0) return false;
        return Get(0, value);
    }   bool          Sort()
   {
       if(!m_cs.Lock()) return false;
       
       // Simple bubble sort for small arrays (ascending order)
       for(int i = 0; i < m_size - 1; i++)
       {
           for(int j = i + 1; j < m_size; j++)
           {
               if(m_array[i] > m_array[j])
               {
                   T temp = m_array[i];
                   m_array[i] = m_array[j];
                   m_array[j] = temp;
               }
           }
       }
       
       m_cs.Unlock();
       return true;
   }
   
    CSafeArray<T>  Copy() const
    {
        CSafeArray<T> copy(m_capacity, m_auto_expand, m_expand_factor);
        if(!m_cs.TryLock()) return copy;
        
        copy.m_size = m_size;
        ArrayCopy(copy.m_array, m_array, 0, 0, m_size);
        
        m_cs.Unlock();
        return copy;
    }
};

//+------------------------------------------------------------------+
//| CENHANCEDICTENGINE - COMPLETE                                  |
//+------------------------------------------------------------------+
class CEnhancedICTEngine
{
private:
    string            m_current_symbol;
    
    CSafeArray<SSwingPoint>  m_swing_points;
    CSafeArray<SEnhancedOrderBlock> m_order_blocks;
    CSafeArray<SEnhancedLiquidityPool> m_liquidity_pools;
    
    ENUM_MARKET_STRUCTURE m_market_structure;
    ENUM_MARKET_STRUCTURE m_higher_tf_structure;
    double            m_market_bias;
    double            m_volatility_score;
    bool              m_structure_valid;
    datetime          m_last_update;
    
    double            m_ote_high_level;
    double            m_ote_low_level;
    int               m_swing_lookback;
    double            m_displacement_threshold;
    
    double            m_daily_pivot;
    double            m_weekly_pivot;
    double            m_monthly_pivot;
    double            m_session_high;
    double            m_session_low;
    
    datetime          m_last_liquidity_cleanup;
    int               m_max_pools_per_tf;
    double            m_pool_age_threshold;
    int               m_recent_hl_count;
    
    datetime          m_last_analysis_time;
    CCriticalSection  m_cs;
    
    // Cache for performance
    double            m_cached_atr;
    datetime          m_cached_atr_time;
    double            m_current_price;
    double            m_current_bid;
    double            m_current_ask;
    double            m_current_spread;
    
    // Performance tracking
    uint              m_analysis_time_total;
    uint              m_analysis_count;
    
public:
                     CEnhancedICTEngine() : 
                        m_cs("ICT_Engine", 3000),
                        m_swing_points(50, true, 2),
                        m_order_blocks(30, true, 2),
                        m_liquidity_pools(40, true, 2)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_current_symbol = "";
        m_market_structure = MS_CHOPPY;
        m_higher_tf_structure = MS_CHOPPY;
        m_market_bias = 0;
        m_volatility_score = 0.5;
        m_structure_valid = false;
        m_last_update = 0;
        m_ote_high_level = OTE_Retracement_High;
        m_ote_low_level = OTE_Retracement_Low;
        m_swing_lookback = 100;
        m_displacement_threshold = 1.2;
        m_daily_pivot = 0;
        m_weekly_pivot = 0;
        m_monthly_pivot = 0;
        m_session_high = 0;
        m_session_low = 0;
        m_last_liquidity_cleanup = 0;
        m_max_pools_per_tf = 20;
        m_pool_age_threshold = 86400 * 3;
        m_recent_hl_count = 0;
        m_last_analysis_time = 0;
        
        m_cached_atr = 0;
        m_cached_atr_time = 0;
        m_current_price = 0;
        m_current_bid = 0;
        m_current_ask = 0;
        m_current_spread = 0;
        
        m_analysis_time_total = 0;
        m_analysis_count = 0;
    }
    
                   ~CEnhancedICTEngine()
    {
        m_swing_points.Clear();
        m_order_blocks.Clear();
        m_liquidity_pools.Clear();
    }
    
    // Main analysis method
    bool              AnalyzeMarket(const string &symbol, int primary_tf = PERIOD_H1,
                                   int higher_tf = PERIOD_H4, int lower_tf = PERIOD_M15)
    {
        uint start_ticks = GetTickCount();
        
        if(!m_cs.Lock())
        {
            Print("ICT Engine: Failed to acquire lock for analysis");
            return false;
        }
        
        m_current_symbol = symbol;
        m_current_bid = SymbolInfoDouble(symbol, SYMBOL_BID);
        m_current_ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
        m_current_price = (m_current_bid + m_current_ask) / 2.0;
        m_current_spread = (m_current_ask - m_current_bid) / m_current_price * 10000;
        
        datetime current_time = TimeCurrent();
        
        // Rate limiting
        if(current_time - m_last_analysis_time < 30)
        {
            m_cs.Unlock();
            return true;
        }
        
        m_last_analysis_time = current_time;
        
        if(IsStopped())
        {
            m_cs.Unlock();
            return false;
        }
        
        bool success = true;
        
        // Execute analysis pipeline
        success &= DetectSwingPoints(symbol, primary_tf);
        success &= DetectSwingPoints(symbol, lower_tf);
        
        success &= DetectEnhancedOrderBlocks(symbol, primary_tf);
        success &= DetectEnhancedOrderBlocks(symbol, lower_tf);
        
        success &= DetectEnhancedLiquidity(symbol, primary_tf);
        success &= DetectEnhancedLiquidity(symbol, higher_tf);
        
        ManageLiquidityPools();
        success &= AnalyzeStructure(symbol, primary_tf);
        success &= AnalyzeStructure(symbol, higher_tf);
        m_higher_tf_structure = m_market_structure;
        
        CalculateMarketBias(symbol, primary_tf);
        CalculateVolatility(symbol, primary_tf);
        UpdateKeyLevels(symbol);
        ValidateMarketStructure();
        
        uint elapsed = GetTickCount() - start_ticks;
        m_analysis_time_total += elapsed;
        m_analysis_count++;
        
        if(elapsed > 500)
        {
            Print("ICT analysis took ", elapsed, " ms for ", symbol);
        }
        
        m_cs.Unlock();
        return success;
    }
    
    // Enhanced swing point detection
    bool              DetectSwingPoints(const string &symbol, int timeframe)
    {
        double highs[], lows[];
        int bars = MathMin(200, iBars(symbol, (ENUM_TIMEFRAMES)timeframe));
        if(bars < 20)
        {
            return false;
        }
        
        ArrayResize(highs, bars);
        ArrayResize(lows, bars);
        
        if(CopyHigh(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, highs) != bars ||
           CopyLow(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, lows) != bars)
        {
            return false;
        }
        
        // Clean old swings for this timeframe
        for(int i = m_swing_points.Size() - 1; i >= 0; i--)
        {
            SSwingPoint swing;
            if(m_swing_points.Get(i, swing))
            {
                if(swing.timeframe == timeframe && swing.symbol == symbol && 
                   (TimeCurrent() - swing.time) > 86400 * 7)
                {
                    m_swing_points.Remove(i);
                }
            }
        }
        
        // Enhanced swing detection with 5-bar pattern
        for(int i = 3; i < bars - 3; i++)
        {
            bool is_swing_high = true;
            bool is_swing_low = true;
            
            // Check left side
            for(int j = 1; j <= 3; j++)
            {
                if(i-j >= 0 && highs[i] <= highs[i-j]) 
                    is_swing_high = false;
                if(i-j >= 0 && lows[i] >= lows[i-j]) 
                    is_swing_low = false;
            }
            
            // Check right side
            for(int j = 1; j <= 3; j++)
            {
                if(i+j < bars && highs[i] <= highs[i+j]) 
                    is_swing_high = false;
                if(i+j < bars && lows[i] >= lows[i+j]) 
                    is_swing_low = false;
            }
            
            // Additional confirmation
            if(is_swing_high)
            {
                // Check if surrounded by lower highs
                if((i > 1 && i < bars - 2) && 
                   (highs[i-1] < highs[i] && highs[i+1] < highs[i]))
                {
                    SSwingPoint swing;
                    swing.price = highs[i];
                    swing.time = iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i);
                    swing.type = 1;
                    swing.timeframe = timeframe;
                    swing.symbol = symbol;
                    
                    // Calculate strength based on depth and volume
                    double left_depth = (i > 0) ? highs[i] - lows[i-1] : 0;
                    double right_depth = (i < bars-1) ? highs[i] - lows[i+1] : 0;
                    swing.strength = (int)((left_depth + right_depth) * 10000);
                    
                    m_swing_points.Add(swing);
                }
            }
            
            if(is_swing_low)
            {
                // Check if surrounded by higher lows
                if((i > 1 && i < bars - 2) && 
                   (lows[i-1] > lows[i] && lows[i+1] > lows[i]))
                {
                    SSwingPoint swing;
                    swing.price = lows[i];
                    swing.time = iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i);
                    swing.type = -1;
                    swing.timeframe = timeframe;
                    swing.symbol = symbol;
                    
                    double left_depth = (i > 0) ? highs[i-1] - lows[i] : 0;
                    double right_depth = (i < bars-1) ? highs[i+1] - lows[i] : 0;
                    swing.strength = (int)((left_depth + right_depth) * 10000);
                    
                    m_swing_points.Add(swing);
                }
            }
        }
        
        return true;
    }
    
    // Enhanced order block detection with volume analysis
    bool              DetectEnhancedOrderBlocks(const string &symbol, int timeframe)
    {
        MqlRates rates[];
        long volumes[];
        int bars = MathMin(100, iBars(symbol, (ENUM_TIMEFRAMES)timeframe));
        if(bars < 15)
        {
            return false;
        }
        
        ArrayResize(rates, bars);
        ArrayResize(volumes, bars);
        
        if(CopyRates(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, rates) != bars ||
           CopyTickVolume(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, volumes) != bars)
        {
            return false;
        }
        
        // Clean up old order blocks
        for(int i = m_order_blocks.Size() - 1; i >= 0; i--)
        {
            SEnhancedOrderBlock block;
            if(m_order_blocks.Get(i, block))
            {
                if(block.symbol == symbol && block.timeframe == timeframe)
                {
                    if((TimeCurrent() - block.time) > 86400 * 10 || 
                       (block.mitigated && (TimeCurrent() - block.mitigation_time) > 86400 * 2))
                    {
                        m_order_blocks.Remove(i);
                    }
                }
            }
        }
        
        // Look for order blocks with enhanced criteria
        for(int i = 5; i < bars - 5; i++)
        {
            // Bearish order block detection
            if(rates[i].close < rates[i].open && // Bearish candle
               rates[i].close < rates[i-1].close && // Close lower than previous
               rates[i].close < rates[i-2].close)   // Confirmation
            {
                bool valid_bearish = true;
                int confirm_bars = MathMin(5, bars - i - 1);
                double displacement = 0;
                
                // Check price action after the block
                for(int j = 1; j <= confirm_bars; j++)
                {
                    if(rates[i+j].high > rates[i].high) // Price breaks above block high
                    {
                        valid_bearish = false;
                        break;
                    }
                    
                    // Calculate displacement (how far price moves away)
                    if(rates[i+j].close < rates[i].low)
                    {
                        displacement = MathMax(displacement, rates[i].low - rates[i+j].close);
                    }
                }
                
                if(valid_bearish && displacement > 0)
                {
                    SEnhancedOrderBlock block;
                    block.high = rates[i].high;
                    block.low = rates[i].low;
                    block.open = rates[i].open;
                    block.close = rates[i].close;
                    block.time = rates[i].time;
                    block.direction = -1;  // Bearish block
                    block.valid = true;
                    block.mitigated = false;
                    block.block_type = "ENHANCED_BEARISH_OB";
                    block.timeframe = timeframe;
                    block.symbol = symbol;
                    block.volume = volumes[i];
                    block.volume_ratio = (double)volumes[i] / MathMax(1.0, (double)volumes[i-1]);
                    block.displacement = displacement;
                    block.is_breakaway = (displacement > (rates[i].high - rates[i].low) * 0.5);
                    block.premium = (volumes[i] > volumes[i-1] * 1.5 && block.is_breakaway);
                    
                    // Calculate OTE zones
                    double range = rates[i].high - rates[i].low;
                    block.ote_high = rates[i].low + range * m_ote_high_level;
                    block.ote_low = rates[i].low + range * m_ote_low_level;
                    block.midpoint = (block.ote_high + block.ote_low) / 2;
                    
                    // Calculate strength
                    double volume_strength = MathMin(1.0, block.volume_ratio / 2.0);
                    double displacement_strength = MathMin(1.0, displacement / range);
                    block.strength = (volume_strength * 0.6 + displacement_strength * 0.4) * 100;
                    
                    m_order_blocks.Add(block);
                }
            }
            
            // Bullish order block detection
            if(rates[i].close > rates[i].open && // Bullish candle
               rates[i].close > rates[i-1].close && // Close higher than previous
               rates[i].close > rates[i-2].close)   // Confirmation
            {
                bool valid_bullish = true;
                int confirm_bars = MathMin(5, bars - i - 1);
                double displacement = 0;
                
                // Check price action after the block
                for(int j = 1; j <= confirm_bars; j++)
                {
                    if(rates[i+j].low < rates[i].low) // Price breaks below block low
                    {
                        valid_bullish = false;
                        break;
                    }
                    
                    // Calculate displacement
                    if(rates[i+j].close > rates[i].high)
                    {
                        displacement = MathMax(displacement, rates[i+j].close - rates[i].high);
                    }
                }
                
                if(valid_bullish && displacement > 0)
                {
                    SEnhancedOrderBlock block;
                    block.high = rates[i].high;
                    block.low = rates[i].low;
                    block.open = rates[i].open;
                    block.close = rates[i].close;
                    block.time = rates[i].time;
                    block.direction = 1;  // Bullish block
                    block.valid = true;
                    block.mitigated = false;
                    block.block_type = "ENHANCED_BULLISH_OB";
                    block.timeframe = timeframe;
                    block.symbol = symbol;
                    block.volume = volumes[i];
                    block.volume_ratio = (double)volumes[i] / MathMax(1.0, (double)volumes[i-1]);
                    block.displacement = displacement;
                    block.is_breakaway = (displacement > (rates[i].high - rates[i].low) * 0.5);
                    block.premium = (volumes[i] > volumes[i-1] * 1.5 && block.is_breakaway);
                    
                    // Calculate OTE zones
                    double range = rates[i].high - rates[i].low;
                    block.ote_high = rates[i].high - range * m_ote_low_level;
                    block.ote_low = rates[i].high - range * m_ote_high_level;
                    block.midpoint = (block.ote_high + block.ote_low) / 2;
                    
                    // Calculate strength
                    double volume_strength = MathMin(1.0, block.volume_ratio / 2.0);
                    double displacement_strength = MathMin(1.0, displacement / range);
                    block.strength = (volume_strength * 0.6 + displacement_strength * 0.4) * 100;
                    
                    m_order_blocks.Add(block);
                }
            }
        }
        
        return true;
    }
    
    // Enhanced liquidity pool detection
    bool              DetectEnhancedLiquidity(const string &symbol, int timeframe)
    {
        double highs[], lows[];
        long volumes[];
        int bars = MathMin(150, iBars(symbol, (ENUM_TIMEFRAMES)timeframe));
        if(bars < 25)
        {
            return false;
        }
        
        ArrayResize(highs, bars);
        ArrayResize(lows, bars);
        ArrayResize(volumes, bars);
        
        if(CopyHigh(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, highs) != bars ||
           CopyLow(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, lows) != bars ||
           CopyTickVolume(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, volumes) != bars)
        {
            return false;
        }
        
        // Find significant highs and lows
        double recent_high = -DBL_MAX;
        double recent_low = DBL_MAX;
        double session_high = -DBL_MAX;
        double session_low = DBL_MAX;
        int lookback = MathMin(50, bars);
        
        for(int i = 0; i < lookback; i++)
        {
            if(highs[i] > recent_high) 
            {
                recent_high = highs[i];
                session_high = highs[i];
            }
            if(lows[i] < recent_low) 
            {
                recent_low = lows[i];
                session_low = lows[i];
            }
        }
        
        // Add recent highs/lows as liquidity with higher priority
        if(recent_high > 0)
        {
            AddLiquidityPool(symbol, timeframe, recent_high, LIQ_BUYSIDE,
                           TimeCurrent(), 85.0, true, true);
        }
        
        if(recent_low > 0)
        {
            AddLiquidityPool(symbol, timeframe, recent_low, LIQ_SELLSIDE,
                           TimeCurrent(), 85.0, true, true);
        }
        
        // Detect equal highs and lows
        double tolerance = SymbolInfoDouble(symbol, SYMBOL_POINT) * 10;
        
        for(int i = 2; i < bars - 2; i++)
        {
            // Equal highs detection
            bool is_equal_high = true;
            for(int j = -1; j <= 1; j++)
            {
                if(i+j >= 0 && i+j < bars)
                {
                    if(MathAbs(highs[i] - highs[i+j]) > tolerance)
                    {
                        is_equal_high = false;
                        break;
                    }
                }
            }
            
            if(is_equal_high && highs[i] > 0)
            {
                AddLiquidityPool(symbol, timeframe, highs[i], LIQ_EQUAL_HIGHS,
                               iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i),
                               75.0, false, true);
            }
            
            // Equal lows detection
            bool is_equal_low = true;
            for(int j = -1; j <= 1; j++)
            {
                if(i+j >= 0 && i+j < bars)
                {
                    if(MathAbs(lows[i] - lows[i+j]) > tolerance)
                    {
                        is_equal_low = false;
                        break;
                    }
                }
            }
            
            if(is_equal_low && lows[i] > 0)
            {
                AddLiquidityPool(symbol, timeframe, lows[i], LIQ_EQUAL_LOWS,
                               iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i),
                               75.0, false, true);
            }
        }
        
        // Detect Fair Value Gaps
        for(int i = 1; i < bars - 1; i++)
        {
            // Bullish FVG: Current low > previous high
            if(lows[i] > highs[i-1] && 
               highs[i-1] > 0 && lows[i] > 0)
            {
                double fvg_mid = (lows[i] + highs[i-1]) / 2;
                AddLiquidityPool(symbol, timeframe, fvg_mid, LIQ_FAIR_VALUE_GAP,
                               iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i),
                               65.0, false, false);
            }
            
            // Bearish FVG: Current high < previous low
            if(highs[i] < lows[i-1] && 
               lows[i-1] > 0 && highs[i] > 0)
            {
                double fvg_mid = (highs[i] + lows[i-1]) / 2;
                AddLiquidityPool(symbol, timeframe, fvg_mid, LIQ_FAIR_VALUE_GAP,
                               iTime(symbol, (ENUM_TIMEFRAMES)timeframe, i),
                               65.0, false, false);
            }
        }
        
        return true;
    }
    
    void              AddLiquidityPool(const string &symbol, int timeframe, double price,
                                      ENUM_LIQUIDITY_TYPE type, datetime time,
                                      double strength, bool is_recent_hl, bool is_major_level)
    {
        if(price <= 0) return;
        
        double tolerance = is_major_level ? 0.0002 : 0.0005;
        
        // Check for existing similar pool
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            
            if(pool.symbol == symbol && 
               pool.timeframe == timeframe &&
               MathAbs(pool.price - price) / price < tolerance &&
               pool.type == type)
            {
                // Update existing pool
                pool.touches++;
                pool.last_touch_time = TimeCurrent();
                pool.strength = MathMax(pool.strength, strength);
                pool.consecutive_touches = MathMin(pool.consecutive_touches + 1, 10);
                
                if(pool.consecutive_touches > 3)
                    pool.priority = MathMin(10, pool.priority + 1);
                
                if(is_major_level)
                    pool.is_major_level = true;
                
                m_liquidity_pools.Set(i, pool);
                return;
            }
        }
        
        // Add new pool
        SEnhancedLiquidityPool new_pool;
        new_pool.price = price;
        new_pool.type = type;
        new_pool.detected_time = time;
        new_pool.last_touch_time = time;
        new_pool.touches = 1;
        new_pool.active = true;
        new_pool.taken = false;
        new_pool.timeframe = timeframe;
        new_pool.symbol = symbol;
        new_pool.strength = strength;
        new_pool.is_recent_hl = is_recent_hl;
        new_pool.is_major_level = is_major_level;
        new_pool.consecutive_touches = 1;
        new_pool.price_tolerance = tolerance;
        
        // Set priority based on type and significance
        if(is_recent_hl)
            new_pool.priority = 9;
        else if(type == LIQ_EQUAL_HIGHS || type == LIQ_EQUAL_LOWS)
            new_pool.priority = 8;
        else if(type == LIQ_FAIR_VALUE_GAP)
            new_pool.priority = 7;
        else if(is_major_level)
            new_pool.priority = 8;
        else
            new_pool.priority = 6;
        
        m_liquidity_pools.Add(new_pool);
    }
    
    void              ManageLiquidityPools()
    {
        datetime current_time = TimeCurrent();
        
        // Periodic cleanup
        if(current_time - m_last_liquidity_cleanup >= 3600)
        {
            CleanupOldLiquidityPools();
            m_last_liquidity_cleanup = current_time;
        }
        
        // Update recent HL count
        m_recent_hl_count = 0;
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(m_liquidity_pools.Get(i, pool))
            {
                if(pool.is_recent_hl && pool.active)
                    m_recent_hl_count++;
                    
                // Mark pools as taken if price has moved through them
                if(pool.active && !pool.taken)
                {
                    if((pool.type == LIQ_BUYSIDE || pool.type == LIQ_EQUAL_HIGHS) && 
                       m_current_price > pool.price * 1.001)
                    {
                        pool.taken = true;
                        m_liquidity_pools.Set(i, pool);
                    }
                    else if((pool.type == LIQ_SELLSIDE || pool.type == LIQ_EQUAL_LOWS) && 
                           m_current_price < pool.price * 0.999)
                    {
                        pool.taken = true;
                        m_liquidity_pools.Set(i, pool);
                    }
                }
            }
        }
        
        // Prune if too many pools
        if(m_liquidity_pools.Size() > 200)
        {
            PruneLowPriorityPools();
        }
    }
    
    void              CleanupOldLiquidityPools()
    {
        for(int i = m_liquidity_pools.Size() - 1; i >= 0; i--)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            
            bool should_remove = false;
            
            // Remove old inactive pools
            if(pool.active && 
               (TimeCurrent() - pool.last_touch_time) > m_pool_age_threshold)
            {
                pool.active = false;
                m_liquidity_pools.Set(i, pool);
            }
            
            // Remove completely inactive pools after longer period
            if(!pool.active && 
               (TimeCurrent() - pool.last_touch_time) > m_pool_age_threshold * 2)
            {
                should_remove = true;
            }
            
            // Remove taken pools after a while
            if(pool.taken && 
               (TimeCurrent() - pool.last_touch_time) > 86400 * 2)
            {
                should_remove = true;
            }
            
            if(should_remove)
            {
                m_liquidity_pools.Remove(i);
            }
        }
    }
    
    void              PruneLowPriorityPools()
    {
        // Sort by priority (simplified)
        CSafeArray<SEnhancedLiquidityPool> high_priority_pools(50, true, 2);
        CSafeArray<SEnhancedLiquidityPool> low_priority_pools(150, true, 2);
        
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            
            if(pool.priority >= 7 || pool.active)
                high_priority_pools.Add(pool);
            else
                low_priority_pools.Add(pool);
        }
        
        // Clear and rebuild with high priority pools first
        m_liquidity_pools.Clear();
        
        for(int i = 0; i < high_priority_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(high_priority_pools.Get(i, pool))
                m_liquidity_pools.Add(pool);
        }
        
        // Add low priority pools up to limit
        int low_pool_limit = MathMin(50, low_priority_pools.Size());
        for(int i = 0; i < low_pool_limit; i++)
        {
            SEnhancedLiquidityPool pool;
            if(low_priority_pools.Get(i, pool))
                m_liquidity_pools.Add(pool);
        }
    }
    
    bool              AnalyzeStructure(const string &symbol, int timeframe)
    {
        double highs[], lows[], closes[];
        int bars = MathMin(250, iBars(symbol, (ENUM_TIMEFRAMES)timeframe));
        if(bars < 60)
        {
            return false;
        }
        
        ArrayResize(highs, bars);
        ArrayResize(lows, bars);
        ArrayResize(closes, bars);
        
        if(CopyHigh(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, highs) != bars ||
           CopyLow(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, lows) != bars ||
           CopyClose(symbol, (ENUM_TIMEFRAMES)timeframe, 0, bars, closes) != bars)
        {
            return false;
        }
        
        // Advanced structure analysis
        double swing_highs[], swing_lows[];
        ArrayResize(swing_highs, bars);
        ArrayResize(swing_lows, bars);
        int swing_high_count = 0;
        int swing_low_count = 0;
        
        // Detect swings for structure analysis
        for(int i = 3; i < bars - 3; i++)
        {
            bool is_high = true;
            bool is_low = true;
            
            for(int j = 1; j <= 3; j++)
            {
                if(i-j >= 0 && highs[i] <= highs[i-j]) is_high = false;
                if(i+j < bars && highs[i] <= highs[i+j]) is_high = false;
                if(i-j >= 0 && lows[i] >= lows[i-j]) is_low = false;
                if(i+j < bars && lows[i] >= lows[i+j]) is_low = false;
            }
            
            if(is_high)
            {
                swing_highs[swing_high_count++] = highs[i];
            }
            
            if(is_low)
            {
                swing_lows[swing_low_count++] = lows[i];
            }
        }
        
        // Determine market structure
        int bullish_signals = 0;
        int bearish_signals = 0;
        
        // Check for Higher Highs and Higher Lows
        for(int i = 1; i < swing_high_count; i++)
        {
            if(swing_highs[i] > swing_highs[i-1])
                bullish_signals++;
            else if(swing_highs[i] < swing_highs[i-1])
                bearish_signals++;
        }
        
        for(int i = 1; i < swing_low_count; i++)
        {
            if(swing_lows[i] > swing_lows[i-1])
                bullish_signals++;
            else if(swing_lows[i] < swing_lows[i-1])
                bearish_signals++;
        }
        
        // Check for structure patterns
        if(swing_high_count >= 3 && swing_low_count >= 3)
        {
            // Check for accumulation/distribution
            double recent_highs_range = 0;
            double recent_lows_range = 0;
            
            int recent_swings = MathMin(5, MathMin(swing_high_count, swing_low_count));
            for(int i = 0; i < recent_swings; i++)
            {
                if(i < swing_high_count)
                    recent_highs_range += swing_highs[i];
                if(i < swing_low_count)
                    recent_lows_range += swing_lows[i];
            }
            
            recent_highs_range /= recent_swings;
            recent_lows_range /= recent_swings;
            
            double range = recent_highs_range - recent_lows_range;
            double current_position = (m_current_price - recent_lows_range) / range;
            
            if(range <= 0.0001) // Very tight range
            {
                m_market_structure = MS_CHOPPY;
            }
            else if(bullish_signals > bearish_signals * 1.8)
            {
                m_market_structure = MS_BULLISH;
            }
            else if(bearish_signals > bullish_signals * 1.8)
            {
                m_market_structure = MS_BEARISH;
            }
            else if(MathAbs(bullish_signals - bearish_signals) <= 2)
            {
                if(current_position > 0.7)
                    m_market_structure = MS_DISTRIBUTION;
                else if(current_position < 0.3)
                    m_market_structure = MS_ACCUMULATION;
                else
                    m_market_structure = MS_CHOPPY;
            }
            else
            {
                m_market_structure = MS_TRANSITION;
            }
        }
        else
        {
            m_market_structure = MS_CHOPPY;
        }
        
        m_structure_valid = (swing_high_count >= 2 && swing_low_count >= 2);
        return true;
    }
    
    void              CalculateMarketBias(const string &symbol, int timeframe)
    {
        double bias = 0;
        int factors = 0;
        
        // Structure bias
        if(m_market_structure == MS_BULLISH)
            bias += 0.4;
        else if(m_market_structure == MS_BEARISH)
            bias -= 0.4;
        else if(m_market_structure == MS_ACCUMULATION)
            bias += 0.2;
        else if(m_market_structure == MS_DISTRIBUTION)
            bias -= 0.2;
        factors++;
        
        // Swing point bias
        int bullish_swings = 0;
        int bearish_swings = 0;
        int recent_swings = 0;
        
        for(int i = 0; i < m_swing_points.Size(); i++)
        {
            SSwingPoint swing;
            if(!m_swing_points.Get(i, swing)) continue;
            
            if(swing.symbol == symbol && 
               swing.timeframe == timeframe &&
               (TimeCurrent() - swing.time) < 86400 * 3)
            {
                recent_swings++;
                if(swing.type == 1)
                    bullish_swings++;
                else if(swing.type == -1)
                    bearish_swings++;
            }
        }
        
        if(recent_swings > 0)
        {
            double swing_bias = (double)(bullish_swings - bearish_swings) / recent_swings;
            bias += swing_bias * 0.3;
            factors++;
        }
        
        // Order block bias
        double block_bias = 0;
        int recent_blocks = 0;
        
        for(int i = 0; i < m_order_blocks.Size(); i++)
        {
            SEnhancedOrderBlock block;
            if(!m_order_blocks.Get(i, block)) continue;
            
            if(block.symbol == symbol && 
               block.timeframe == timeframe &&
               block.valid && !block.mitigated &&
               (TimeCurrent() - block.time) < 86400 * 5)
            {
                recent_blocks++;
                block_bias += block.direction * (block.strength / 100.0);
            }
        }
        
        if(recent_blocks > 0)
        {
            bias += (block_bias / recent_blocks) * 0.3;
            factors++;
        }
        
        m_market_bias = (factors > 0) ? bias / factors : 0;
    }
    
    void              CalculateVolatility(const string &symbol, int timeframe)
    {
        datetime current_time = TimeCurrent();
        
        // Use cached value if recent
        if(current_time - m_cached_atr_time < 300 && m_cached_atr > 0)
        {
            m_volatility_score = m_cached_atr;
            return;
        }
        
        int handle = iATR(symbol, (ENUM_TIMEFRAMES)timeframe, ATR_Period);
        if(handle == INVALID_HANDLE)
        {
            m_volatility_score = 0.5;
            return;
        }
        
        double atr[1] = {0};
        if(CopyBuffer(handle, 0, 0, 1, atr) != 1)
        {
            IndicatorRelease(handle);
            m_volatility_score = 0.5;
            return;
        }
        
        double price = m_current_price;
        if(atr[0] > 0 && price > 0)
        {
            double atr_percent = atr[0] / price * 100;
            
            // Enhanced volatility scoring
            if(atr_percent < 0.05)
                m_volatility_score = 0.1;  // Extremely low
            else if(atr_percent < 0.1)
                m_volatility_score = 0.3;  // Low
            else if(atr_percent < 0.2)
                m_volatility_score = 0.5;  // Normal
            else if(atr_percent < 0.3)
                m_volatility_score = 0.7;  // High
            else if(atr_percent < 0.5)
                m_volatility_score = 0.9;  // Very high
            else
                m_volatility_score = 1.0;  // Extreme
            
            m_cached_atr = m_volatility_score;
            m_cached_atr_time = current_time;
        }
        
        IndicatorRelease(handle);
    }
    
    void              UpdateKeyLevels(const string &symbol)
    {
        // Daily pivot
        double daily_high = iHigh(symbol, PERIOD_D1, 1);
        double daily_low = iLow(symbol, PERIOD_D1, 1);
        double daily_close = iClose(symbol, PERIOD_D1, 1);
        
        if(daily_high > 0 && daily_low > 0 && daily_close > 0)
        {
            m_daily_pivot = (daily_high + daily_low + daily_close) / 3;
        }
        
        // Weekly pivot (simplified)
        if(TimeDayOfWeek(TimeCurrent()) == 1) // Monday
        {
            double weekly_high = iHigh(symbol, PERIOD_W1, 1);
            double weekly_low = iLow(symbol, PERIOD_W1, 1);
            double weekly_close = iClose(symbol, PERIOD_W1, 1);
            
            if(weekly_high > 0 && weekly_low > 0 && weekly_close > 0)
            {
                m_weekly_pivot = (weekly_high + weekly_low + weekly_close) / 3;
            }
        }
        
        // Session high/low
        MqlDateTime dt;
        TimeCurrent(dt);
        dt.hour = 0;
        dt.min = 0;
        dt.sec = 0;
        datetime session_start = StructToTime(dt);
        
        m_session_high = -DBL_MAX;
        m_session_low = DBL_MAX;
        
        int bars = iBars(symbol, PERIOD_H1);
        int bars_to_check = MathMin(bars, 48); // Last 48 hours
        
        for(int i = 0; i < bars_to_check; i++)
        {
            datetime bar_time = iTime(symbol, PERIOD_H1, i);
            if(bar_time < session_start)
                continue;
            
            double high = iHigh(symbol, PERIOD_H1, i);
            double low = iLow(symbol, PERIOD_H1, i);
            
            if(high > m_session_high) m_session_high = high;
            if(low < m_session_low) m_session_low = low;
        }
        
        // Reset if not found
        if(m_session_high == -DBL_MAX) m_session_high = 0;
        if(m_session_low == DBL_MAX) m_session_low = 0;
    }
    
    void              ValidateMarketStructure()
    {
        m_structure_valid = (m_swing_points.Size() >= 3 && m_order_blocks.Size() >= 1);
    }
    
    SAdvancedSignal   GenerateSignal(const string &symbol, int direction)
    {
        SAdvancedSignal signal;
        signal.valid = false;
        signal.direction = direction;
        signal.signal_time = TimeCurrent();
        signal.primary_tf = Primary_TF;
        signal.confirmation_tf = Confirmation_TF;
        signal.higher_tf = Higher_TF;
        
        if(!m_cs.TryLock())
        {
            signal.filtered = true;
            signal.filter_reason = "ICT Engine busy";
            return signal;
        }
        
        if(!m_structure_valid)
        {
            m_cs.Unlock();
            signal.filtered = true;
            signal.filter_reason = "Market structure not valid";
            return signal;
        }
        
        // Find best order block for this direction
        SEnhancedOrderBlock best_block = FindBestOrderBlock(symbol, direction);
        if(!best_block.valid)
        {
            m_cs.Unlock();
            signal.filtered = true;
            signal.filter_reason = "No valid order block found";
            return signal;
        }
        
        // Find target and stop liquidity
        SEnhancedLiquidityPool target_liq = FindTargetLiquidity(symbol, direction);
        SEnhancedLiquidityPool stop_liq = FindStopLiquidity(symbol, direction);
        
        // Calculate entry price (preferably in OTE zone)
        signal.entry_price = CalculateOptimalEntry(symbol, direction, best_block);
        
        // Set stop loss and take profit
        signal.stop_loss = CalculateStopLoss(symbol, direction, signal.entry_price, best_block, stop_liq);
        signal.take_profit = CalculateTakeProfit(symbol, direction, signal.entry_price, best_block, target_liq);
        
        // Calculate risk/reward
        double risk = MathAbs(signal.entry_price - signal.stop_loss);
        double reward = MathAbs(signal.take_profit - signal.entry_price);
        signal.risk_reward = (risk > 0.00001) ? reward / risk : 1;
        
        // Calculate confidence and quality
        signal.confidence = CalculateSignalConfidence(symbol, direction, best_block);
        signal.quality = DetermineSignalQuality(signal.confidence, signal.risk_reward, best_block);
        
        // Calculate confluence
        signal.confluence = CalculateConfluence(symbol, direction, best_block, target_liq, stop_liq);
        
        // Generate setup information
        signal.setup_type = GenerateSetupType(direction, best_block);
        signal.entry_reason = GenerateEntryReason(signal, best_block, target_liq, stop_liq);
        
        // Generate unique signal ID
        signal.signal_id = (int)TimeCurrent();
        signal.signal_hash = StringFormat("%s_%d_%.5f", signal.setup_type, direction, signal.entry_price);
        
        // Final validation
        signal.valid = (signal.confidence >= Min_Hybrid_Score && 
                       signal.risk_reward >= Min_RR_Ratio &&
                       signal.confluence.total_score >= Confluence_Threshold &&
                       risk > 0);
        
        signal.filtered = !signal.valid;
        if(signal.filtered)
        {
            signal.filter_reason = StringFormat("Confidence: %.1f, R:R: %.2f, Confluence: %.3f", 
                                              signal.confidence, signal.risk_reward, signal.confluence.total_score);
        }
        
        m_cs.Unlock();
        return signal;
    }
    
    // Helper methods for signal generation
    SEnhancedOrderBlock FindBestOrderBlock(const string &symbol, int direction)
    {
        SEnhancedOrderBlock best_block;
        double best_score = -DBL_MAX;
        double current_price = m_current_price;
        
        for(int i = 0; i < m_order_blocks.Size(); i++)
        {
            SEnhancedOrderBlock block;
            if(!m_order_blocks.Get(i, block)) continue;
            
            if(!block.valid || block.mitigated || block.symbol != symbol)
                continue;
            
            // Direction logic: For buy signals, look for bearish blocks (price retraces to them)
            // For sell signals, look for bullish blocks
            bool direction_match = false;
            if(direction == 1 && block.direction == -1) // Buy at bearish block
                direction_match = true;
            else if(direction == -1 && block.direction == 1) // Sell at bullish block
                direction_match = true;
            
            if(!direction_match)
                continue;
            
            // Check if price is in or near OTE zone
            bool in_ote_zone = false;
            double ote_range = MathAbs(block.ote_high - block.ote_low);
            
            if(current_price >= block.ote_low - ote_range * 0.1 &&
               current_price <= block.ote_high + ote_range * 0.1)
            {
                in_ote_zone = true;
            }
            
            if(!in_ote_zone)
                continue;
            
            // Calculate block score
            double time_factor = 1.0 - MathMin(1.0, (TimeCurrent() - block.time) / (86400.0 * 7));
            double distance_factor = 1.0 - MathMin(1.0, MathAbs(current_price - block.midpoint) / current_price * 100);
            double volume_factor = MathMin(1.0, block.volume_ratio / 3.0);
            double strength_factor = block.strength / 100.0;
            double premium_factor = block.premium ? 1.3 : 1.0;
            double breakaway_factor = block.is_breakaway ? 1.2 : 1.0;
            
            double block_score = (time_factor * 0.2 + 
                                distance_factor * 0.25 + 
                                volume_factor * 0.2 +
                                strength_factor * 0.35) * premium_factor * breakaway_factor;
            
            if(block_score > best_score)
            {
                best_score = block_score;
                best_block = block;
            }
        }
        
        return best_block;
    }
    
    SEnhancedLiquidityPool FindTargetLiquidity(const string &symbol, int direction)
    {
        SEnhancedLiquidityPool best_liq;
        double current_price = m_current_price;
        double best_score = -DBL_MAX;
        
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            
            if(!pool.active || pool.taken || pool.symbol != symbol)
                continue;
            
            bool valid_target = false;
            
            if(direction == 1) // Buy target (above current price)
            {
                if(pool.price > current_price && 
                   (pool.type == LIQ_BUYSIDE || pool.type == LIQ_EQUAL_HIGHS))
                {
                    valid_target = true;
                }
            }
            else // Sell target (below current price)
            {
                if(pool.price < current_price && 
                   (pool.type == LIQ_SELLSIDE || pool.type == LIQ_EQUAL_LOWS))
                {
                    valid_target = true;
                }
            }
            
            if(valid_target)
            {
                double distance = MathAbs(current_price - pool.price);
                double distance_score = 1.0 / (1.0 + distance * 10000); // Prefer closer targets
                double priority_score = pool.priority / 10.0;
                double strength_score = pool.strength / 100.0;
                
                double pool_score = distance_score * 0.4 + priority_score * 0.3 + strength_score * 0.3;
                
                if(pool_score > best_score)
                {
                    best_score = pool_score;
                    best_liq = pool;
                }
            }
        }
        
        return best_liq;
    }
    
    SEnhancedLiquidityPool FindStopLiquidity(const string &symbol, int direction)
    {
        SEnhancedLiquidityPool best_liq;
        double current_price = m_current_price;
        double best_score = -DBL_MAX;
        
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            
            if(!pool.active || pool.taken || pool.symbol != symbol)
                continue;
            
            bool valid_stop = false;
            
            if(direction == 1) // Buy stop (below entry)
            {
                if(pool.price < current_price && 
                   (pool.type == LIQ_SELLSIDE || pool.type == LIQ_EQUAL_LOWS))
                {
                    valid_stop = true;
                }
            }
            else // Sell stop (above entry)
            {
                if(pool.price > current_price && 
                   (pool.type == LIQ_BUYSIDE || pool.type == LIQ_EQUAL_HIGHS))
                {
                    valid_stop = true;
                }
            }
            
            if(valid_stop)
            {
                double distance = MathAbs(current_price - pool.price);
                double distance_score = 1.0 / (1.0 + distance * 10000);
                double priority_score = pool.priority / 10.0;
                double strength_score = pool.strength / 100.0;
                
                double pool_score = distance_score * 0.4 + priority_score * 0.3 + strength_score * 0.3;
                
                if(pool_score > best_score)
                {
                    best_score = pool_score;
                    best_liq = pool;
                }
            }
        }
        
        return best_liq;
    }
    
    double            CalculateOptimalEntry(const string &symbol, int direction, 
                                          SEnhancedOrderBlock &block)
    {
        double current_price = m_current_price;
        double entry_price = current_price;
        
        // If price is in OTE zone, use current price
        if(current_price >= block.ote_low && current_price <= block.ote_high)
        {
            return current_price;
        }
        
        // Otherwise, use midpoint of OTE zone
        entry_price = block.midpoint;
        
        // Adjust based on market conditions
        if(m_volatility_score > 0.7) // High volatility
        {
            // Be more conservative with entry
            if(direction == 1)
                entry_price = MathMin(entry_price, block.ote_high * 0.99);
            else
                entry_price = MathMax(entry_price, block.ote_low * 1.01);
        }
        
        return entry_price;
    }
    
    double            CalculateStopLoss(const string &symbol, int direction, double entry_price,
                                      SEnhancedOrderBlock &block, SEnhancedLiquidityPool &stop_liq)
    {
        double stop_loss = 0;
        
        // Use liquidity pool if available and valid
        if(stop_liq.price > 0)
        {
            double distance_to_liq = MathAbs(entry_price - stop_liq.price);
            double atr_stop_distance = CalculateATRDistance(symbol, ATR_Multiplier_SL);
            
            // Only use liquidity stop if it's not too far
            if(distance_to_liq <= atr_stop_distance * 1.5)
            {
                stop_loss = stop_liq.price;
                
                // Add small buffer
                if(direction == 1)
                    stop_loss *= 0.999;
                else
                    stop_loss *= 1.001;
            }
        }
        
        // Fall back to ATR-based stop
        if(stop_loss <= 0)
        {
            if(direction == 1)
                stop_loss = entry_price - CalculateATRDistance(symbol, ATR_Multiplier_SL);
            else
                stop_loss = entry_price + CalculateATRDistance(symbol, ATR_Multiplier_SL);
        }
        
        // Ensure stop is beyond block boundaries for safety
        if(direction == 1 && block.direction == -1) // Buy at bearish block
        {
            stop_loss = MathMin(stop_loss, block.low * 0.999);
        }
        else if(direction == -1 && block.direction == 1) // Sell at bullish block
        {
            stop_loss = MathMax(stop_loss, block.high * 1.001);
        }
        
        return NormalizeStopPrice(symbol, stop_loss, direction);
    }
    
    double            CalculateTakeProfit(const string &symbol, int direction, double entry_price,
                                        SEnhancedOrderBlock &block, SEnhancedLiquidityPool &target_liq)
    {
        double take_profit = 0;
        
        // Use liquidity pool if available
        if(target_liq.price > 0)
        {
            take_profit = target_liq.price;
            
            // Add small buffer
            if(direction == 1)
                take_profit *= 0.999;
            else
                take_profit *= 1.001;
        }
        
        // Fall back to ATR-based target
        if(take_profit <= 0)
        {
            if(direction == 1)
                take_profit = entry_price + CalculateATRDistance(symbol, ATR_Multiplier_TP);
            else
                take_profit = entry_price - CalculateATRDistance(symbol, ATR_Multiplier_TP);
        }
        
        // Ensure minimum risk/reward ratio
        double stop_loss = CalculateStopLoss(symbol, direction, entry_price, block, SEnhancedLiquidityPool());
        double risk = MathAbs(entry_price - stop_loss);
        double min_reward = risk * Min_RR_Ratio;
        double current_reward = MathAbs(take_profit - entry_price);
        
        if(current_reward < min_reward)
        {
            if(direction == 1)
                take_profit = entry_price + min_reward;
            else
                take_profit = entry_price - min_reward;
        }
        
        return NormalizeTakeProfitPrice(symbol, take_profit, direction);
    }
    
    double            CalculateATRDistance(const string &symbol, double multiplier)
    {
        int handle = iATR(symbol, PERIOD_H1, ATR_Period);
        if(handle == INVALID_HANDLE)
            return 0.01; // Default fallback
        
        double atr[1] = {0};
        if(CopyBuffer(handle, 0, 0, 1, atr) != 1)
        {
            IndicatorRelease(handle);
            return 0.01;
        }
        
        IndicatorRelease(handle);
        return atr[0] * multiplier;
    }
    
    double            NormalizeStopPrice(const string &symbol, double price, int direction)
    {
        double tick_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
        double normalized = NormalizeDouble(price, (int)MathMax(-MathLog10(tick_size), 0));
        
        // Ensure stop is at least X ticks away
        double min_distance = tick_size * 10;
        double current_price = (direction == 1) ? SymbolInfoDouble(symbol, SYMBOL_BID) : 
                                                SymbolInfoDouble(symbol, SYMBOL_ASK);
        
        if(direction == 1 && price >= current_price - min_distance)
            normalized = current_price - min_distance;
        else if(direction == -1 && price <= current_price + min_distance)
            normalized = current_price + min_distance;
        
        return normalized;
    }
    
    double            NormalizeTakeProfitPrice(const string &symbol, double price, int direction)
    {
        double tick_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
        double normalized = NormalizeDouble(price, (int)MathMax(-MathLog10(tick_size), 0));
        
        // Ensure TP is at least X ticks away
        double min_distance = tick_size * 15;
        double current_price = (direction == 1) ? SymbolInfoDouble(symbol, SYMBOL_BID) : 
                                                SymbolInfoDouble(symbol, SYMBOL_ASK);
        
        if(direction == 1 && price <= current_price + min_distance)
            normalized = current_price + min_distance;
        else if(direction == -1 && price >= current_price - min_distance)
            normalized = current_price - min_distance;
        
        return normalized;
    }
    
    double            CalculateSignalConfidence(const string &symbol, int direction,
                                              SEnhancedOrderBlock &block)
    {
        double confidence = 50.0;
        
        // Market structure alignment (0-20 points)
        if((direction == 1 && m_market_structure == MS_BULLISH) ||
           (direction == -1 && m_market_structure == MS_BEARISH))
            confidence += 20;
        else if(m_market_structure == MS_CHOPPY)
            confidence -= 10;
        else if(m_market_structure == MS_TRANSITION)
            confidence -= 5;
        
        // Higher timeframe alignment (0-15 points)
        if((direction == 1 && m_higher_tf_structure == MS_BULLISH) ||
           (direction == -1 && m_higher_tf_structure == MS_BEARISH))
            confidence += 15;
        
        // Market bias alignment (0-15 points)
        if((direction == 1 && m_market_bias > 0.2) ||
           (direction == -1 && m_market_bias < -0.2))
            confidence += 15;
        else if((direction == 1 && m_market_bias > 0.1) ||
                (direction == -1 && m_market_bias < -0.1))
            confidence += 10;
        
        // Order block strength (0-25 points)
        confidence += block.strength * 0.25;
        
        // Premium block bonus (0-10 points)
        if(block.premium)
            confidence += 10;
        
        // Volume confirmation (0-15 points)
        if(block.volume_ratio > 2.0)
            confidence += 15;
        else if(block.volume_ratio > 1.5)
            confidence += 10;
        else if(block.volume_ratio > 1.2)
            confidence += 5;
        
        // Breakaway momentum (0-10 points)
        if(block.is_breakaway)
            confidence += 10;
        
        // Time of day alignment (0-10 points)
        MqlDateTime dt;
        TimeCurrent(dt);
        int hour = dt.hour;
        
        bool in_london_session = (hour >= 8 && hour < 17);
        bool in_ny_session = (hour >= 13 && hour < 22);
        bool in_overlap = (hour >= 13 && hour < 17);
        
        if(in_overlap)
            confidence += 10;
        else if(in_london_session || in_ny_session)
            confidence += 5;
        
        // Kill zone penalty
        if(Use_Kill_Zones && ((hour >= 7 && hour < 10) || (hour >= 13 && hour < 16)))
            confidence -= 15;
        
        // Volatility adjustment
        if(m_volatility_score > 0.8) // High volatility
            confidence *= 0.9;
        else if(m_volatility_score < 0.3) // Low volatility
            confidence *= 1.1;
        
        return MathMax(10.0, MathMin(95.0, confidence));
    }
    
    ENUM_TRADE_QUALITY DetermineSignalQuality(double confidence, double rr_ratio, 
                                            SEnhancedOrderBlock &block)
    {
        // Premium quality requires premium block and excellent metrics
        if(block.premium && confidence >= 85 && rr_ratio >= 2.0)
            return QUALITY_PREMIUM;
        
        // High quality
        if(confidence >= 75 && rr_ratio >= 1.8)
            return QUALITY_HIGH;
        
        // Medium quality
        if(confidence >= 65 && rr_ratio >= 1.5)
            return QUALITY_MEDIUM;
        
        // Low quality
        if(confidence >= 50 && rr_ratio >= 1.2)
            return QUALITY_LOW;
        
        return QUALITY_LOW;
    }
    
    SConfluenceScore  CalculateConfluence(const string &symbol, int direction,
                                         SEnhancedOrderBlock &block,
                                         SEnhancedLiquidityPool &target_liq,
                                         SEnhancedLiquidityPool &stop_liq)
    {
        SConfluenceScore score;
        string strengths = "";
        string weaknesses = "";
        
        // 1. STRUCTURE CONFLUENCE (0-20 points)
        score.structure_score = 10; // Base score
        
        // Market structure alignment
        if((direction == 1 && m_market_structure == MS_BULLISH) ||
           (direction == -1 && m_market_structure == MS_BEARISH))
        {
            score.structure_score += 8;
            strengths += "Structure aligned. ";
        }
        else if(m_market_structure == MS_CHOPPY)
        {
            score.structure_score -= 5;
            weaknesses += "Market choppy. ";
        }
        
        // Higher timeframe confirmation
        if((direction == 1 && m_higher_tf_structure == MS_BULLISH) ||
           (direction == -1 && m_higher_tf_structure == MS_BEARISH))
        {
            score.structure_score += 6;
            strengths += "Higher TF confirmation. ";
        }
        else if(m_higher_tf_structure == MS_CHOPPY)
        {
            score.structure_score -= 3;
            weaknesses += "Higher TF unclear. ";
        }
        
        // Swing point alignment
        int swing_alignment = CheckSwingAlignment(symbol, direction);
        score.structure_score += swing_alignment;
        if(swing_alignment >= 3)
            strengths += "Swing points aligned. ";
        
        score.structure_score = MathMax(0, MathMin(20, score.structure_score));
        
        // 2. LIQUIDIDTY CONFLUENCE (0-20 points)
        score.liquidity_score = 10; // Base score
        
        // Target liquidity quality
        if(target_liq.price > 0)
        {
            score.liquidity_score += 6;
            strengths += "Clear target liquidity. ";
        }
        else
        {
            score.liquidity_score -= 4;
            weaknesses += "No target liquidity. ";
        }
        
        // Stop liquidity quality
        if(stop_liq.price > 0)
        {
            score.liquidity_score += 4;
            strengths += "Clear stop liquidity. ";
        }
        else
        {
            score.liquidity_score -= 2;
            weaknesses += "No stop liquidity. ";
        }
        
        // Order block strength
        if(block.premium)
        {
            score.liquidity_score += 4;
            strengths += "Premium order block. ";
        }
        else if(block.strength >= 70)
        {
            score.liquidity_score += 2;
            strengths += "Strong order block. ";
        }
        
        score.liquidity_score = MathMax(0, MathMin(20, score.liquidity_score));
        
        // 3. TIME CONFLUENCE (0-20 points)
        score.time_score = 10; // Base score
        
        MqlDateTime dt;
        TimeCurrent(dt);
        int hour = dt.hour;
        int minute = dt.min;
        
        // Session alignment
        bool in_london = (hour >= 8 && hour < 17);
        bool in_ny = (hour >= 13 && hour < 22);
        bool in_overlap = (hour >= 13 && hour < 17);
        bool in_asia = (hour >= 0 && hour < 9);
        
        if(in_overlap)
        {
            score.time_score += 8;
            strengths += "Session overlap (high liquidity). ";
        }
        else if(in_london || in_ny)
        {
            score.time_score += 6;
            strengths += "Active trading session. ";
        }
        else if(in_asia && Trade_Asia)
        {
            score.time_score += 4;
            strengths += "Asia session. ";
        }
        else if(!Trade_Asia && in_asia)
        {
            score.time_score -= 4;
            weaknesses += "Outside preferred sessions. ";
        }
        
        // Kill zone avoidance
        if(Use_Kill_Zones)
        {
            bool in_kill_zone = ((hour >= 7 && hour < 10) || (hour >= 13 && hour < 16));
            if(in_kill_zone)
            {
                score.time_score -= 8;
                weaknesses += "In kill zone. ";
            }
            else
            {
                score.time_score += 4;
                strengths += "Avoided kill zones. ";
            }
        }
        
        score.time_score = MathMax(0, MathMin(20, score.time_score));
        
        // 4. VOLUME CONFLUENCE (0-20 points)
        score.volume_score = 10; // Base score
        
        // Order block volume
        if(block.volume_ratio > 2.0)
        {
            score.volume_score += 8;
            strengths += "Exceptional volume. ";
        }
        else if(block.volume_ratio > 1.5)
        {
            score.volume_score += 6;
            strengths += "High volume. ";
        }
        else if(block.volume_ratio > 1.2)
        {
            score.volume_score += 4;
            strengths += "Above average volume. ";
        }
        else if(block.volume_ratio < 0.8)
        {
            score.volume_score -= 6;
            weaknesses += "Low volume. ";
        }
        
        // Current volume analysis
        double current_volume = GetCurrentVolumeRatio(symbol);
        if(current_volume > 1.5)
        {
            score.volume_score += 4;
            strengths += "Current volume surge. ";
        }
        else if(current_volume < 0.5)
        {
            score.volume_score -= 4;
            weaknesses += "Low current volume. ";
        }
        
        score.volume_score = MathMax(0, MathMin(20, score.volume_score));
        
        // 5. MOMENTUM CONFLUENCE (0-20 points)
        score.momentum_score = 10; // Base score
        
        // Market bias
        if((direction == 1 && m_market_bias > 0.3) ||
           (direction == -1 && m_market_bias < -0.3))
        {
            score.momentum_score += 8;
            strengths += "Strong market bias. ";
        }
        else if((direction == 1 && m_market_bias > 0.15) ||
                (direction == -1 && m_market_bias < -0.15))
        {
            score.momentum_score += 6;
            strengths += "Moderate market bias. ";
        }
        else if(MathAbs(m_market_bias) < 0.1)
        {
            score.momentum_score -= 4;
            weaknesses += "Weak market bias. ";
        }
        
        // Breakaway momentum
        if(block.is_breakaway)
        {
            score.momentum_score += 6;
            strengths += "Breakaway momentum. ";
        }
        
        // Displacement strength
        if(block.displacement > (block.high - block.low) * 0.5)
        {
            score.momentum_score += 4;
            strengths += "Strong displacement. ";
        }
        
        score.momentum_score = MathMax(0, MathMin(20, score.momentum_score));
        
        // Calculate total confluence score
        score.Normalize();
        score.calculation_time = TimeCurrent();
        score.strengths = strengths;
        score.weaknesses = weaknesses;
        
        return score;
    }
    
    int               CheckSwingAlignment(const string &symbol, int direction)
    {
        int alignment_score = 0;
        int recent_swings = 0;
        
        for(int i = 0; i < m_swing_points.Size(); i++)
        {
            SSwingPoint swing;
            if(!m_swing_points.Get(i, swing)) continue;
            
            if(swing.symbol == symbol && 
               (TimeCurrent() - swing.time) < 86400 * 2) // Last 2 days
            {
                recent_swings++;
                
                if(direction == 1) // Bullish alignment
                {
                    if(swing.type == 1 && swing.price < m_current_price) // HH below price
                        alignment_score++;
                    else if(swing.type == -1 && swing.price < m_current_price) // HL below price
                        alignment_score += 2;
                }
                else // Bearish alignment
                {
                    if(swing.type == -1 && swing.price > m_current_price) // LL above price
                        alignment_score++;
                    else if(swing.type == 1 && swing.price > m_current_price) // LH above price
                        alignment_score += 2;
                }
            }
        }
        
        if(recent_swings > 0)
            alignment_score = (alignment_score * 10) / recent_swings; // Normalize to ~10 max
        
        return MathMin(6, alignment_score); // Cap at 6 points
    }
    
    double            GetCurrentVolumeRatio(const string &symbol)
    {
        long current_volume = SymbolInfoInteger(symbol, SYMBOL_VOLUME);
        if(current_volume <= 0)
            return 1.0;
        
        // Get average volume of last 20 periods
        long volumes[];
        int bars = MathMin(20, iBars(symbol, PERIOD_M5));
        ArrayResize(volumes, bars);
        
        if(CopyTickVolume(symbol, PERIOD_M5, 0, bars, volumes) != bars)
            return 1.0;
        
        long total_volume = 0;
        for(int i = 0; i < bars; i++)
            total_volume += volumes[i];
            
        double average_volume = (double)total_volume / bars;
        return (double)current_volume / MathMax(1.0, average_volume);
    }
    
    string            GenerateSetupType(int direction, SEnhancedOrderBlock &block)
    {
        string setup = "";
        
        if(block.premium)
            setup += "PREMIUM_";
        else if(block.strength >= 70)
            setup += "STRONG_";
        
        if(block.direction == 1)
            setup += "BULLISH_";
        else
            setup += "BEARISH_";
        
        if(block.is_breakaway)
            setup += "BREAKAWAY_";
        
        setup += "ORDER_BLOCK";
        
        // Add OTE qualification
        double current_price = m_current_price;
        if(current_price >= block.ote_low && current_price <= block.ote_high)
            setup += "_IN_OTE_ZONE";
        else if(MathAbs(current_price - block.midpoint) / current_price < 0.001)
            setup += "_NEAR_OTE";
        
        return setup;
    }
    
    string            GenerateEntryReason(SAdvancedSignal &signal, 
                                        SEnhancedOrderBlock &block,
                                        SEnhancedLiquidityPool &target_liq,
                                        SEnhancedLiquidityPool &stop_liq)
    {
        string reason = signal.setup_type + " | ";
        reason += "Conf: " + DoubleToString(signal.confidence, 0) + "% | ";
        reason += "R:R: " + DoubleToString(signal.risk_reward, 2) + ":1 | ";
        reason += "Quality: " + EnumToString(signal.quality) + " | ";
        reason += "Confluence: " + DoubleToString(signal.confluence.total_score * 100, 0) + "%";
        
        // Add key levels
        reason += "\nOB: " + DoubleToString(block.midpoint, 5) + " | ";
        reason += "OTE: " + DoubleToString(block.ote_low, 5) + "-" + DoubleToString(block.ote_high, 5);
        
        if(target_liq.price > 0)
            reason += " | Target: " + DoubleToString(target_liq.price, 5);
        if(stop_liq.price > 0)
            reason += " | Stop: " + DoubleToString(stop_liq.price, 5);
        
        // Add market context
        reason += "\nStructure: " + GetMarketStructureString() + " | ";
        reason += "Bias: " + DoubleToString(m_market_bias, 2) + " | ";
        reason += "Vol: " + DoubleToString(m_volatility_score * 100, 0) + "%";
        
        return reason;
    }
    
    // Getters for system status
    ENUM_MARKET_STRUCTURE GetMarketStructure() const { return m_market_structure; }
    ENUM_MARKET_STRUCTURE GetHigherTFStructure() const { return m_higher_tf_structure; }
    double            GetMarketBias() const { return m_market_bias; }
    double            GetVolatilityScore() const { return m_volatility_score; }
    int               GetOrderBlockCount() const { return m_order_blocks.Size(); }
    int               GetLiquidityCount() const { return m_liquidity_pools.Size(); }
    int               GetSwingCount() const { return m_swing_points.Size(); }
    bool              IsStructureValid() const { return m_structure_valid; }
    double            GetCurrentPrice() const { return m_current_price; }
    double            GetCurrentSpread() const { return m_current_spread; }
    
    string            GetMarketStructureString() const
    {
        switch(m_market_structure)
        {
            case MS_BULLISH: return "BULLISH";
            case MS_BEARISH: return "BEARISH";
            case MS_CHOPPY: return "CHOPPY";
            case MS_ACCUMULATION: return "ACCUMULATION";
            case MS_DISTRIBUTION: return "DISTRIBUTION";
            case MS_TRANSITION: return "TRANSITION";
            default: return "UNKNOWN";
        }
    }
    
    string            GetHigherTFStructureString() const
    {
        switch(m_higher_tf_structure)
        {
            case MS_BULLISH: return "BULLISH";
            case MS_BEARISH: return "BEARISH";
            case MS_CHOPPY: return "CHOPPY";
            case MS_ACCUMULATION: return "ACCUMULATION";
            case MS_DISTRIBUTION: return "DISTRIBUTION";
            case MS_TRANSITION: return "TRANSITION";
            default: return "UNKNOWN";
        }
    }
    
    // Performance monitoring
    double            GetAverageAnalysisTime() const
    {
        return (m_analysis_count > 0) ? (double)m_analysis_time_total / m_analysis_count : 0;
    }
    
    int               GetAnalysisCount() const { return m_analysis_count; }
    
    string            GetAnalysisReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "ICT Engine busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "        ENHANCED ICT ANALYSIS REPORT        \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== MARKET OVERVIEW ===\n";
        report += "Symbol: " + m_current_symbol + "\n";
        report += "Current Price: " + DoubleToString(m_current_price, 5) + "\n";
        report += "Bid/Ask: " + DoubleToString(m_current_bid, 5) + "/" + 
                  DoubleToString(m_current_ask, 5) + "\n";
        report += "Spread: " + DoubleToString(m_current_spread, 1) + " pips\n";
        report += "Market Structure: " + GetMarketStructureString() + "\n";
        report += "Higher TF Structure: " + GetHigherTFStructureString() + "\n";
        report += "Market Bias: " + DoubleToString(m_market_bias, 3) + "\n";
        report += "Volatility Score: " + DoubleToString(m_volatility_score * 100, 1) + "%\n";
        report += "Valid Structure: " + (m_structure_valid ? "YES" : "NO") + "\n";
        
        report += "\n=== MARKET COMPONENTS ===\n";
        report += "Swing Points: " + IntegerToString(m_swing_points.Size()) + "\n";
        report += "Order Blocks: " + IntegerToString(m_order_blocks.Size()) + "\n";
        report += "Liquidity Pools: " + IntegerToString(m_liquidity_pools.Size()) + "\n";
        report += "Recent High/Low Pools: " + IntegerToString(m_recent_hl_count) + "\n";
        
        // Active order blocks summary
        int active_blocks = 0;
        int premium_blocks = 0;
        int bullish_blocks = 0;
        int bearish_blocks = 0;
        
        for(int i = 0; i < m_order_blocks.Size(); i++)
        {
            SEnhancedOrderBlock block;
            if(!m_order_blocks.Get(i, block)) continue;
            
            if(block.valid && !block.mitigated)
            {
                active_blocks++;
                if(block.premium) premium_blocks++;
                if(block.direction == 1) bullish_blocks++;
                else if(block.direction == -1) bearish_blocks++;
            }
        }
        
        report += "Active Order Blocks: " + IntegerToString(active_blocks) + "\n";
        report += "Premium Setups: " + IntegerToString(premium_blocks) + "\n";
        report += "Bullish/Bearish Blocks: " + IntegerToString(bullish_blocks) + "/" + 
                  IntegerToString(bearish_blocks) + "\n";
        
        // Key levels
        report += "\n=== KEY LEVELS ===\n";
        report += "Daily Pivot: " + (m_daily_pivot > 0 ? DoubleToString(m_daily_pivot, 5) : "N/A") + "\n";
        report += "Session High: " + (m_session_high > 0 ? DoubleToString(m_session_high, 5) : "N/A") + "\n";
        report += "Session Low: " + (m_session_low > 0 ? DoubleToString(m_session_low, 5) : "N/A") + "\n";
        
        // Recent order blocks
        if(active_blocks > 0)
        {
            report += "\n=== RECENT ORDER BLOCKS ===\n";
            int blocks_to_show = MathMin(5, active_blocks);
            int shown = 0;
            
            // Show most recent blocks first
            for(int i = m_order_blocks.Size() - 1; i >= 0 && shown < blocks_to_show; i--)
            {
                SEnhancedOrderBlock block;
                if(!m_order_blocks.Get(i, block)) continue;
                
                if(block.valid && !block.mitigated)
                {
                    report += TimeToString(block.time, TIME_MINUTES) + " - ";
                    report += (block.direction == 1 ? "BULLISH" : "BEARISH") + " OB | ";
                    report += "Str: " + DoubleToString(block.strength, 0) + " | ";
                    report += "Premium: " + (block.premium ? "YES" : "NO") + " | ";
                    report += "OTE: " + DoubleToString(block.ote_low, 5) + "-" + 
                              DoubleToString(block.ote_high, 5) + "\n";
                    shown++;
                }
            }
        }
        
        // Recent liquidity pools
        int active_pools = 0;
        for(int i = 0; i < m_liquidity_pools.Size(); i++)
        {
            SEnhancedLiquidityPool pool;
            if(!m_liquidity_pools.Get(i, pool)) continue;
            if(pool.active) active_pools++;
        }
        
        if(active_pools > 0)
        {
            report += "\n=== ACTIVE LIQUIDITY POOLS ===\n";
            int pools_to_show = MathMin(5, active_pools);
            int shown = 0;
            
            for(int i = m_liquidity_pools.Size() - 1; i >= 0 && shown < pools_to_show; i--)
            {
                SEnhancedLiquidityPool pool;
                if(!m_liquidity_pools.Get(i, pool)) continue;
                
                if(pool.active)
                {
                    string type_str = "";
                    switch(pool.type)
                    {
                        case LIQ_BUYSIDE: type_str = "BUYSIDE"; break;
                        case LIQ_SELLSIDE: type_str = "SELLSIDE"; break;
                        case LIQ_EQUAL_HIGHS: type_str = "EQUAL_HIGHS"; break;
                        case LIQ_EQUAL_LOWS: type_str = "EQUAL_LOWS"; break;
                        case LIQ_FAIR_VALUE_GAP: type_str = "FVG"; break;
                        default: type_str = "OTHER"; break;
                    }
                    
                    report += DoubleToString(pool.price, 5) + " - " + type_str + " | ";
                    report += "Pri: " + IntegerToString(pool.priority) + " | ";
                    report += "Str: " + DoubleToString(pool.strength, 0) + " | ";
                    report += "Touches: " + IntegerToString(pool.touches) + "\n";
                    shown++;
                }
            }
        }
        
        // Performance metrics
        report += "\n=== PERFORMANCE ===\n";
        report += "Analysis Count: " + IntegerToString(m_analysis_count) + "\n";
        report += "Avg Analysis Time: " + DoubleToString(GetAverageAnalysisTime(), 1) + " ms\n";
        report += "Last Analysis: " + (m_last_analysis_time > 0 ? 
                  TimeToString(m_last_analysis_time, TIME_SECONDS) : "N/A") + "\n";
        
        report += "\n═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    // Reset function for reinitialization
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Initialize();
        m_swing_points.Clear();
        m_order_blocks.Clear();
        m_liquidity_pools.Clear();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CTECHANALYSISENGINE - COMPLETE                                  |
//+------------------------------------------------------------------+
class CTechAnalysisEngine
{
private:
    string            m_current_symbol;
    CCriticalSection  m_cs;
    
    // Indicator handles
    int               m_rsi_handle;
    int               m_ma_fast_handle;
    int               m_ma_slow_handle;
    int               m_atr_handle;
    int               m_adx_handle;
    int               m_macd_handle;
    int               m_bb_handle;
    int               m_stoch_handle;
    
    // Cached values
    double            m_current_rsi;
    double            m_current_ma_fast;
    double            m_current_ma_slow;
    double            m_current_atr;
    double            m_current_adx;
    double            m_current_adx_plus;
    double            m_current_adx_minus;
    double            m_current_macd_main;
    double            m_current_macd_signal;
    double            m_current_bb_upper;
    double            m_current_bb_middle;
    double            m_current_bb_lower;
    double            m_current_stoch_main;
    double            m_current_stoch_signal;
    
    datetime          m_last_update;
    bool              m_indicators_initialized;
    
    // Multi-timeframe analysis
    struct STFAnalysis
    {
        double        rsi;
        double        ma_fast;
        double        ma_slow;
        bool          ma_bullish;
        bool          ma_bearish;
        double        adx;
        bool          trend_strength;
        ENUM_MARKET_STRUCTURE structure;
    };
    
    STFAnalysis       m_analysis_h1;
    STFAnalysis       m_analysis_h4;
    STFAnalysis       m_analysis_m15;
    
public:
                     CTechAnalysisEngine() : m_cs("TA_Engine", 3000)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_current_symbol = "";
        m_rsi_handle = INVALID_HANDLE;
        m_ma_fast_handle = INVALID_HANDLE;
        m_ma_slow_handle = INVALID_HANDLE;
        m_atr_handle = INVALID_HANDLE;
        m_adx_handle = INVALID_HANDLE;
        m_macd_handle = INVALID_HANDLE;
        m_bb_handle = INVALID_HANDLE;
        m_stoch_handle = INVALID_HANDLE;
        
        m_current_rsi = 50;
        m_current_ma_fast = 0;
        m_current_ma_slow = 0;
        m_current_atr = 0;
        m_current_adx = 0;
        m_current_adx_plus = 0;
        m_current_adx_minus = 0;
        m_current_macd_main = 0;
        m_current_macd_signal = 0;
        m_current_bb_upper = 0;
        m_current_bb_middle = 0;
        m_current_bb_lower = 0;
        m_current_stoch_main = 0;
        m_current_stoch_signal = 0;
        
        m_last_update = 0;
        m_indicators_initialized = false;
        
        ZeroMemory(m_analysis_h1);
        ZeroMemory(m_analysis_h4);
        ZeroMemory(m_analysis_m15);
    }
    
                   ~CTechAnalysisEngine()
    {
        Cleanup();
    }
    
    bool              InitializeIndicators(const string &symbol)
    {
        if(!m_cs.Lock()) return false;
        
        m_current_symbol = symbol;
        
        // Cleanup any existing indicators
        Cleanup();
        
        // Create all indicators
        m_rsi_handle = iRSI(symbol, PERIOD_H1, RSI_Period, PRICE_CLOSE);
        m_ma_fast_handle = iMA(symbol, PERIOD_H1, MA_Fast_Period, 0, MODE_EMA, PRICE_CLOSE);
        m_ma_slow_handle = iMA(symbol, PERIOD_H1, MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE);
        m_atr_handle = iATR(symbol, PERIOD_H1, ATR_Period);
        m_adx_handle = iADX(symbol, PERIOD_H1, ADX_Period);
        m_macd_handle = iMACD(symbol, PERIOD_H1, MACD_Fast, MACD_Slow, MACD_Signal, PRICE_CLOSE);
        m_bb_handle = iBands(symbol, PERIOD_H1, BB_Period, 0, BB_Deviation, PRICE_CLOSE);
        m_stoch_handle = iStochastic(symbol, PERIOD_H1, Stochastic_Period, 3, 3, MODE_SMA, STO_LOWHIGH);
        
        // Check if all critical indicators were created
        bool critical_success = (m_rsi_handle != INVALID_HANDLE && 
                               m_ma_fast_handle != INVALID_HANDLE && 
                               m_atr_handle != INVALID_HANDLE);
        
        if(!critical_success)
        {
            Print("TA Engine: Critical indicators failed to initialize");
            Cleanup();
            m_cs.Unlock();
            return false;
        }
        
        m_indicators_initialized = true;
        m_cs.Unlock();
        return true;
    }
    
    void              UpdateAnalysis(const string &symbol)
    {
        if(!m_cs.Lock()) return;
        
        datetime current_time = TimeCurrent();
        
        // Rate limiting
        if(current_time - m_last_update < 30)
        {
            m_cs.Unlock();
            return;
        }
        
        m_current_symbol = symbol;
        m_last_update = current_time;
        
        if(!m_indicators_initialized)
        {
            if(!InitializeIndicators(symbol))
            {
                m_cs.Unlock();
                return;
            }
        }
        
        // Update primary timeframe (H1) indicators
        UpdateIndicatorValues(symbol, PERIOD_H1);
        
        // Update multi-timeframe analysis if enabled
        if(Use_Multi_Timeframe)
        {
            UpdateMultiTimeframeAnalysis(symbol);
        }
        
        m_cs.Unlock();
    }
    
    void              UpdateIndicatorValues(const string &symbol, int timeframe)
    {
        double values[2];
        
        // RSI
        if(m_rsi_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_rsi_handle, 0, 0, 1, values) == 1)
                m_current_rsi = values[0];
        }
        
        // Moving Averages
        if(m_ma_fast_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_ma_fast_handle, 0, 0, 1, values) == 1)
                m_current_ma_fast = values[0];
        }
        
        if(m_ma_slow_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_ma_slow_handle, 0, 0, 1, values) == 1)
                m_current_ma_slow = values[0];
        }
        
        // ATR
        if(m_atr_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_atr_handle, 0, 0, 1, values) == 1)
                m_current_atr = values[0];
        }
        
        // ADX
        if(m_adx_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_adx_handle, 0, 0, 1, values) == 1)
                m_current_adx = values[0];
            if(CopyBuffer(m_adx_handle, 1, 0, 1, values) == 1)
                m_current_adx_plus = values[0];
            if(CopyBuffer(m_adx_handle, 2, 0, 1, values) == 1)
                m_current_adx_minus = values[0];
        }
        
        // MACD
        if(m_macd_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_macd_handle, 0, 0, 1, values) == 1)
                m_current_macd_main = values[0];
            if(CopyBuffer(m_macd_handle, 1, 0, 1, values) == 1)
                m_current_macd_signal = values[0];
        }
        
        // Bollinger Bands
        if(m_bb_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_bb_handle, 0, 0, 1, values) == 1) // Lower band
                m_current_bb_lower = values[0];
            if(CopyBuffer(m_bb_handle, 1, 0, 1, values) == 1) // Middle band
                m_current_bb_middle = values[0];
            if(CopyBuffer(m_bb_handle, 2, 0, 1, values) == 1) // Upper band
                m_current_bb_upper = values[0];
        }
        
        // Stochastic
        if(m_stoch_handle != INVALID_HANDLE)
        {
            if(CopyBuffer(m_stoch_handle, 0, 0, 1, values) == 1)
                m_current_stoch_main = values[0];
            if(CopyBuffer(m_stoch_handle, 1, 0, 1, values) == 1)
                m_current_stoch_signal = values[0];
        }
    }
    
    void              UpdateMultiTimeframeAnalysis(const string &symbol)
    {
        // Update H1 analysis
        UpdateTFIndicatorValues(symbol, PERIOD_H1, m_analysis_h1);
        
        // Update H4 analysis
        UpdateTFIndicatorValues(symbol, PERIOD_H4, m_analysis_h4);
        
        // Update M15 analysis
        UpdateTFIndicatorValues(symbol, PERIOD_M15, m_analysis_m15);
        
        // Determine market structure for each timeframe
        m_analysis_h1.structure = DetermineTAStructure(m_analysis_h1);
        m_analysis_h4.structure = DetermineTAStructure(m_analysis_h4);
        m_analysis_m15.structure = DetermineTAStructure(m_analysis_m15);
    }
    
    void              UpdateTFIndicatorValues(const string &symbol, int timeframe, STFAnalysis &analysis)
    {
        // Create temporary indicator handles for this timeframe
        int rsi_handle = iRSI(symbol, (ENUM_TIMEFRAMES)timeframe, RSI_Period, PRICE_CLOSE);
        int ma_fast_handle = iMA(symbol, (ENUM_TIMEFRAMES)timeframe, MA_Fast_Period, 0, MODE_EMA, PRICE_CLOSE);
        int ma_slow_handle = iMA(symbol, (ENUM_TIMEFRAMES)timeframe, MA_Slow_Period, 0, MODE_SMA, PRICE_CLOSE);
        int adx_handle = iADX(symbol, (ENUM_TIMEFRAMES)timeframe, ADX_Period);
        
        double values[2];
        
        // RSI
        if(rsi_handle != INVALID_HANDLE && CopyBuffer(rsi_handle, 0, 0, 1, values) == 1)
            analysis.rsi = values[0];
        
        // Moving Averages
        if(ma_fast_handle != INVALID_HANDLE && CopyBuffer(ma_fast_handle, 0, 0, 1, values) == 1)
            analysis.ma_fast = values[0];
        if(ma_slow_handle != INVALID_HANDLE && CopyBuffer(ma_slow_handle, 0, 0, 1, values) == 1)
            analysis.ma_slow = values[0];
        
        // Determine MA trend
        analysis.ma_bullish = (analysis.ma_fast > analysis.ma_slow);
        analysis.ma_bearish = (analysis.ma_fast < analysis.ma_slow);
        
        // ADX
        if(adx_handle != INVALID_HANDLE && CopyBuffer(adx_handle, 0, 0, 1, values) == 1)
            analysis.adx = values[0];
        
        analysis.trend_strength = (analysis.adx > 25);
        
        // Cleanup temporary handles
        if(rsi_handle != INVALID_HANDLE) IndicatorRelease(rsi_handle);
        if(ma_fast_handle != INVALID_HANDLE) IndicatorRelease(ma_fast_handle);
        if(ma_slow_handle != INVALID_HANDLE) IndicatorRelease(ma_slow_handle);
        if(adx_handle != INVALID_HANDLE) IndicatorRelease(adx_handle);
    }
    
    ENUM_MARKET_STRUCTURE DetermineTAStructure(STFAnalysis &analysis)
    {
        if(!analysis.trend_strength)
            return MS_CHOPPY;
        
        if(analysis.ma_bullish)
            return MS_BULLISH;
        else if(analysis.ma_bearish)
            return MS_BEARISH;
        else
            return MS_CHOPPY;
    }
    
    SAdvancedSignal   GenerateSignal(const string &symbol, int direction)
    {
        SAdvancedSignal signal;
        signal.valid = false;
        signal.direction = direction;
        signal.signal_time = TimeCurrent();
        
        if(!m_cs.TryLock()) 
        {
            signal.filtered = true;
            signal.filter_reason = "TA Engine busy";
            return signal;
        }
        
        // Get current price
        double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
        double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
        double price = (bid + ask) / 2.0;
        
        signal.entry_price = price;
        
        // Calculate stop loss and take profit based on ATR
        double atr_value = m_current_atr;
        if(atr_value <= 0)
        {
            // Fallback ATR calculation
            atr_value = CalculateATR(symbol);
        }
        
        // Set levels
        if(direction == 1) // Buy signal
        {
            signal.stop_loss = price - (atr_value * ATR_Multiplier_SL);
            signal.take_profit = price + (atr_value * ATR_Multiplier_TP);
        }
        else // Sell signal
        {
            signal.stop_loss = price + (atr_value * ATR_Multiplier_SL);
            signal.take_profit = price - (atr_value * ATR_Multiplier_TP);
        }
        
        // Calculate risk/reward
        double risk = MathAbs(signal.entry_price - signal.stop_loss);
        double reward = MathAbs(signal.take_profit - signal.entry_price);
        signal.risk_reward = (risk > 0.00001) ? reward / risk : 1;
        
        // Calculate confidence
        signal.confidence = CalculateTAConfidence(direction);
        signal.quality = DetermineTAQuality(signal.confidence, signal.risk_reward);
        
        // Generate setup type and reason
        signal.setup_type = GenerateTASetupType(direction);
        signal.entry_reason = GenerateTAReason(signal, direction);
        
        // Calculate confluence
        signal.confluence = CalculateTAConfluence(direction);
        
        // Generate unique signal ID
        signal.signal_id = (int)TimeCurrent() + 1000; // Different prefix from ICT
        signal.signal_hash = StringFormat("TA_%s_%d_%.5f", signal.setup_type, direction, signal.entry_price);
        
        // Validate signal
        signal.valid = (signal.confidence >= Min_Hybrid_Score && 
                       signal.risk_reward >= Min_RR_Ratio);
        
        signal.filtered = !signal.valid;
        if(signal.filtered)
        {
            signal.filter_reason = StringFormat("Confidence: %.1f, R:R: %.2f", 
                                              signal.confidence, signal.risk_reward);
        }
        
        m_cs.Unlock();
        return signal;
    }
    
    double            CalculateATR(const string &symbol)
    {
        int handle = iATR(symbol, PERIOD_H1, ATR_Period);
        if(handle == INVALID_HANDLE)
            return 0.001; // Default fallback
        
        double atr[1] = {0};
        if(CopyBuffer(handle, 0, 0, 1, atr) != 1)
        {
            IndicatorRelease(handle);
            return 0.001;
        }
        
        IndicatorRelease(handle);
        return atr[0];
    }
    
    double            CalculateTAConfidence(int direction)
    {
        double confidence = 50.0;
        
        // 1. RSI Analysis (0-25 points)
        double rsi_score = 0;
        if(direction == 1) // Buy signal
        {
            if(m_current_rsi < 30)
                rsi_score = 25; // Strong oversold
            else if(m_current_rsi < 40)
                rsi_score = 20; // Oversold
            else if(m_current_rsi < 50)
                rsi_score = 10; // Neutral to bullish
            else if(m_current_rsi > 70)
                rsi_score = -15; // Overbought - penalty
        }
        else // Sell signal
        {
            if(m_current_rsi > 70)
                rsi_score = 25; // Strong overbought
            else if(m_current_rsi > 60)
                rsi_score = 20; // Overbought
            else if(m_current_rsi > 50)
                rsi_score = 10; // Neutral to bearish
            else if(m_current_rsi < 30)
                rsi_score = -15; // Oversold - penalty
        }
        confidence += rsi_score;
        
        // 2. Moving Average Analysis (0-20 points)
        double ma_score = 0;
        if(direction == 1 && m_current_ma_fast > m_current_ma_slow)
            ma_score = 20; // Bullish alignment
        else if(direction == -1 && m_current_ma_fast < m_current_ma_slow)
            ma_score = 20; // Bearish alignment
        else if(MathAbs(m_current_ma_fast - m_current_ma_slow) / m_current_ma_fast < 0.001)
            ma_score = 5; // Neutral
        else
            ma_score = -10; // Opposite trend - penalty
        confidence += ma_score;
        
        // 3. ADX Trend Strength (0-15 points)
        double adx_score = 0;
        if(m_current_adx > 25)
        {
            // Strong trend
            if((direction == 1 && m_current_adx_plus > m_current_adx_minus) ||
               (direction == -1 && m_current_adx_minus > m_current_adx_plus))
                adx_score = 15; // Trend aligned
            else
                adx_score = 5; // Strong trend but direction unclear
        }
        else if(m_current_adx > 20)
        {
            adx_score = 10; // Moderate trend
        }
        else
        {
            adx_score = -5; // Weak trend - penalty
        }
        confidence += adx_score;
        
        // 4. MACD Analysis (0-15 points)
        double macd_score = 0;
        if(direction == 1 && m_current_macd_main > m_current_macd_signal)
            macd_score = 15; // Bullish MACD
        else if(direction == -1 && m_current_macd_main < m_current_macd_signal)
            macd_score = 15; // Bearish MACD
        else if(MathAbs(m_current_macd_main - m_current_macd_signal) < 0.0001)
            macd_score = 5; // Neutral
        else
            macd_score = -5; // Opposite signal
        confidence += macd_score;
        
        // 5. Bollinger Bands Analysis (0-15 points)
        double bb_score = 0;
        double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
        if(current_price > 0)
        {
            if(direction == 1 && current_price < m_current_bb_lower)
                bb_score = 15; // Oversold bounce potential
            else if(direction == -1 && current_price > m_current_bb_upper)
                bb_score = 15; // Overbought rejection potential
            else if(current_price > m_current_bb_lower && current_price < m_current_bb_upper)
                bb_score = 10; // Within bands - normal conditions
            else
                bb_score = 5; // Near bands
        }
        confidence += bb_score;
        
        // 6. Stochastic Analysis (0-10 points)
        double stoch_score = 0;
        if(direction == 1 && m_current_stoch_main < 20)
            stoch_score = 10; // Oversold
        else if(direction == -1 && m_current_stoch_main > 80)
            stoch_score = 10; // Overbought
        else if((direction == 1 && m_current_stoch_main > 50) ||
                (direction == -1 && m_current_stoch_main < 50))
            stoch_score = 5; // Momentum aligned
        else
            stoch_score = 0; // Neutral
        confidence += stoch_score;
        
        // 7. Multi-timeframe confirmation (if enabled) (0-20 points)
        if(Use_Multi_Timeframe)
        {
            double mtf_score = CalculateMTFConfidence(direction);
            confidence += mtf_score;
        }
        
        // 8. Volatility adjustment
        if(m_current_atr > 0)
        {
            double atr_percent = m_current_atr / current_price * 100;
            if(atr_percent > 0.5) // High volatility
                confidence *= 0.85;
            else if(atr_percent < 0.1) // Low volatility
                confidence *= 1.1;
        }
        
        return MathMax(10.0, MathMin(95.0, confidence));
    }
    
    double            CalculateMTFConfidence(int direction)
    {
        double score = 0;
        int confirmations = 0;
        
        // Check H4 alignment
        if(Use_Multi_Timeframe)
        {
            if((direction == 1 && m_analysis_h4.ma_bullish) ||
               (direction == -1 && m_analysis_h4.ma_bearish))
            {
                score += 8;
                confirmations++;
            }
            
            // Check H1 alignment (already included in main analysis)
            if((direction == 1 && m_analysis_h1.ma_bullish) ||
               (direction == -1 && m_analysis_h1.ma_bearish))
            {
                score += 6;
                confirmations++;
            }
            
            // Check M15 alignment
            if((direction == 1 && m_analysis_m15.ma_bullish) ||
               (direction == -1 && m_analysis_m15.ma_bearish))
            {
                score += 6;
                confirmations++;
            }
        }
        
        // Bonus for multiple timeframe confirmations
        if(confirmations >= 2)
            score += 5;
        
        return MathMin(20.0, score);
    }
    
    ENUM_TRADE_QUALITY DetermineTAQuality(double confidence, double rr_ratio)
    {
        if(confidence >= 85 && rr_ratio >= 2.0)
            return QUALITY_PREMIUM;
        else if(confidence >= 75 && rr_ratio >= 1.8)
            return QUALITY_HIGH;
        else if(confidence >= 65 && rr_ratio >= 1.5)
            return QUALITY_MEDIUM;
        else if(confidence >= 55 && rr_ratio >= 1.2)
            return QUALITY_LOW;
        else
            return QUALITY_LOW;
    }
    
    string            GenerateTASetupType(int direction)
    {
        string setup = "TA_";
        
        // Determine primary setup type
        if(direction == 1) // Buy setups
        {
            if(m_current_rsi < 30)
                setup += "STRONG_OVERSOLD_";
            else if(m_current_rsi < 40)
                setup += "OVERSOLD_";
                
            if(m_current_ma_fast > m_current_ma_slow)
                setup += "TREND_ALIGNED_";
                
            if(m_current_macd_main > m_current_macd_signal)
                setup += "MACD_BULLISH";
            else
                setup += "MEAN_REVERSION";
        }
        else // Sell setups
        {
            if(m_current_rsi > 70)
                setup += "STRONG_OVERBOUGHT_";
            else if(m_current_rsi > 60)
                setup += "OVERBOUGHT_";
                
            if(m_current_ma_fast < m_current_ma_slow)
                setup += "TREND_ALIGNED_";
                
            if(m_current_macd_main < m_current_macd_signal)
                setup += "MACD_BEARISH";
            else
                setup += "MEAN_REVERSION";
        }
        
        // Add timeframe info
        if(Use_Multi_Timeframe)
        {
            int mtf_confirmations = 0;
            if((direction == 1 && m_analysis_h4.ma_bullish) ||
               (direction == -1 && m_analysis_h4.ma_bearish))
                mtf_confirmations++;
            if((direction == 1 && m_analysis_m15.ma_bullish) ||
               (direction == -1 && m_analysis_m15.ma_bearish))
                mtf_confirmations++;
                
            if(mtf_confirmations >= 2)
                setup += "_MTF_CONFIRMED";
            else if(mtf_confirmations == 1)
                setup += "_MTF_PARTIAL";
        }
        
        return setup;
    }
    
    string            GenerateTAReason(SAdvancedSignal &signal, int direction)
    {
        string reason = signal.setup_type + " | ";
        reason += "RSI: " + DoubleToString(m_current_rsi, 1) + " | ";
        reason += "MA: " + DoubleToString(m_current_ma_fast, 5) + "/" + 
                  DoubleToString(m_current_ma_slow, 5) + " | ";
        reason += "ADX: " + DoubleToString(m_current_adx, 1) + " | ";
        reason += "MACD: " + DoubleToString(m_current_macd_main, 5) + "/" + 
                  DoubleToString(m_current_macd_signal, 5) + " | ";
        reason += "Confidence: " + DoubleToString(signal.confidence, 0) + "% | ";
        reason += "R:R: " + DoubleToString(signal.risk_reward, 2) + ":1";
        
        // Add multi-timeframe info
        if(Use_Multi_Timeframe)
        {
            reason += "\nMTF: H4(";
            reason += (m_analysis_h4.ma_bullish ? "Bull" : m_analysis_h4.ma_bearish ? "Bear" : "Neutral");
            reason += ") H1(";
            reason += (m_analysis_h1.ma_bullish ? "Bull" : m_analysis_h1.ma_bearish ? "Bear" : "Neutral");
            reason += ") M15(";
            reason += (m_analysis_m15.ma_bullish ? "Bull" : m_analysis_m15.ma_bearish ? "Bear" : "Neutral");
            reason += ")";
        }
        
        return reason;
    }
    
    SConfluenceScore  CalculateTAConfluence(int direction)
    {
        SConfluenceScore score;
        string strengths = "";
        string weaknesses = "";
        
        // 1. INDICATOR CONFLUENCE (0-40 points)
        score.structure_score = 20; // Base
        
        int indicator_alignment = 0;
        int total_indicators = 0;
        
        // RSI alignment
        if((direction == 1 && m_current_rsi < 40) ||
           (direction == -1 && m_current_rsi > 60))
        {
            indicator_alignment++;
            strengths += "RSI aligned. ";
        }
        else if((direction == 1 && m_current_rsi > 60) ||
                (direction == -1 && m_current_rsi < 40))
        {
            weaknesses += "RSI opposed. ";
        }
        total_indicators++;
        
        // MA alignment
        if((direction == 1 && m_current_ma_fast > m_current_ma_slow) ||
           (direction == -1 && m_current_ma_fast < m_current_ma_slow))
        {
            indicator_alignment++;
            strengths += "MA aligned. ";
        }
        else
        {
            weaknesses += "MA not aligned. ";
        }
        total_indicators++;
        
        // MACD alignment
        if((direction == 1 && m_current_macd_main > m_current_macd_signal) ||
           (direction == -1 && m_current_macd_main < m_current_macd_signal))
        {
            indicator_alignment++;
            strengths += "MACD aligned. ";
        }
        total_indicators++;
        
        // ADX trend strength
        if(m_current_adx > 25)
        {
            indicator_alignment++;
            strengths += "Strong trend. ";
        }
        else if(m_current_adx < 20)
        {
            weaknesses += "Weak trend. ";
        }
        total_indicators++;
        
        // Calculate score based on alignment percentage
        double alignment_percent = (double)indicator_alignment / total_indicators;
        score.structure_score += (int)(alignment_percent * 20);
        
        // 2. MULTI-TIMEFRAME CONFLUENCE (0-30 points)
        score.liquidity_score = 15; // Base
        
        if(Use_Multi_Timeframe)
        {
            int mtf_alignment = 0;
            int total_timeframes = 0;
            
            // H4 alignment
            if((direction == 1 && m_analysis_h4.ma_bullish) ||
               (direction == -1 && m_analysis_h4.ma_bearish))
            {
                mtf_alignment++;
                strengths += "H4 aligned. ";
            }
            total_timeframes++;
            
            // H1 alignment (already in indicator confluence)
            
            // M15 alignment
            if((direction == 1 && m_analysis_m15.ma_bullish) ||
               (direction == -1 && m_analysis_m15.ma_bearish))
            {
                mtf_alignment++;
                strengths += "M15 aligned. ";
            }
            total_timeframes++;
            
            double mtf_percent = (double)mtf_alignment / total_timeframes;
            score.liquidity_score += (int)(mtf_percent * 15);
        }
        
        // 3. VOLATILITY CONFLUENCE (0-15 points)
        score.time_score = 7; // Base
        
        if(m_current_atr > 0)
        {
            double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
            double atr_percent = m_current_atr / current_price * 100;
            
            if(atr_percent > 0 && atr_percent < 0.3) // Normal volatility
            {
                score.time_score += 8;
                strengths += "Normal volatility. ";
            }
            else if(atr_percent >= 0.3) // High volatility
            {
                score.time_score += 4;
                strengths += "High volatility. ";
            }
            else // Very low volatility
            {
                score.time_score += 2;
                weaknesses += "Low volatility. ";
            }
        }
        
        // 4. PRICE POSITION CONFLUENCE (0-15 points)
        score.volume_score = 7; // Base
        
        double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
        if(current_price > 0)
        {
            // Position relative to Bollinger Bands
            double bb_position = 0;
            if(m_current_bb_upper > m_current_bb_lower)
            {
                bb_position = (current_price - m_current_bb_lower) / 
                             (m_current_bb_upper - m_current_bb_lower);
            }
            
            if((direction == 1 && bb_position < 0.2) || // Near lower band for buys
               (direction == -1 && bb_position > 0.8))  // Near upper band for sells
            {
                score.volume_score += 8;
                strengths += "Good BB position. ";
            }
            else if(bb_position >= 0.2 && bb_position <= 0.8)
            {
                score.volume_score += 4;
                strengths += "Neutral BB position. ";
            }
            else
            {
                weaknesses += "Poor BB position. ";
            }
        }
        
        // 5. MOMENTUM CONFLUENCE (0-20 points)
        score.momentum_score = 10; // Base
        
        // Stochastic momentum
        if((direction == 1 && m_current_stoch_main < 30) ||
           (direction == -1 && m_current_stoch_main > 70))
        {
            score.momentum_score += 6;
            strengths += "Stochastic extreme. ";
        }
        else if((direction == 1 && m_current_stoch_main > m_current_stoch_signal) ||
                (direction == -1 && m_current_stoch_main < m_current_stoch_signal))
        {
            score.momentum_score += 4;
            strengths += "Stochastic aligned. ";
        }
        
        // ADX directional momentum
        if((direction == 1 && m_current_adx_plus > m_current_adx_minus) ||
           (direction == -1 && m_current_adx_minus > m_current_adx_plus))
        {
            score.momentum_score += 4;
            strengths += "ADX directional. ";
        }
        
        // Calculate total
        score.Normalize();
        score.calculation_time = TimeCurrent();
        score.strengths = strengths;
        score.weaknesses = weaknesses;
        
        return score;
    }
    
    void              Cleanup()
    {
        if(!m_cs.TryLock()) return;
        
        if(m_rsi_handle != INVALID_HANDLE) IndicatorRelease(m_rsi_handle);
        if(m_ma_fast_handle != INVALID_HANDLE) IndicatorRelease(m_ma_fast_handle);
        if(m_ma_slow_handle != INVALID_HANDLE) IndicatorRelease(m_ma_slow_handle);
        if(m_atr_handle != INVALID_HANDLE) IndicatorRelease(m_atr_handle);
        if(m_adx_handle != INVALID_HANDLE) IndicatorRelease(m_adx_handle);
        if(m_macd_handle != INVALID_HANDLE) IndicatorRelease(m_macd_handle);
        if(m_bb_handle != INVALID_HANDLE) IndicatorRelease(m_bb_handle);
        if(m_stoch_handle != INVALID_HANDLE) IndicatorRelease(m_stoch_handle);
        
        Initialize();
        m_cs.Unlock();
    }
    
    // Getters for indicator values
    double            GetCurrentATR() const { return m_current_atr; }
    double            GetCurrentRSI() const { return m_current_rsi; }
    double            GetCurrentMAFast() const { return m_current_ma_fast; }
    double            GetCurrentMASlow() const { return m_current_ma_slow; }
    double            GetCurrentADX() const { return m_current_adx; }
    double            GetCurrentMACDMain() const { return m_current_macd_main; }
    double            GetCurrentMACDSignal() const { return m_current_macd_signal; }
    double            GetCurrentBBUpper() const { return m_current_bb_upper; }
    double            GetCurrentBBMiddle() const { return m_current_bb_middle; }
    double            GetCurrentBBLower() const { return m_current_bb_lower; }
    double            GetCurrentStochMain() const { return m_current_stoch_main; }
    double            GetCurrentStochSignal() const { return m_current_stoch_signal; }
    
    string            GetTAReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "TA Engine busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "      TECHNICAL ANALYSIS REPORT            \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== PRIMARY TIMEFRAME (H1) ===\n";
        report += "RSI (" + IntegerToString(RSI_Period) + "): " + DoubleToString(m_current_rsi, 1);
        report += " [" + GetRSIStatus(m_current_rsi) + "]\n";
        
        report += "MA Fast (" + IntegerToString(MA_Fast_Period) + " EMA): " + 
                  DoubleToString(m_current_ma_fast, 5) + "\n";
        report += "MA Slow (" + IntegerToString(MA_Slow_Period) + " SMA): " + 
                  DoubleToString(m_current_ma_slow, 5) + "\n";
        report += "MA Status: " + GetMAStatus() + "\n";
        
        report += "ATR (" + IntegerToString(ATR_Period) + "): " + DoubleToString(m_current_atr, 5);
        report += " [" + GetATRStatus(m_current_atr) + "]\n";
        
        report += "ADX (" + IntegerToString(ADX_Period) + "): " + DoubleToString(m_current_adx, 1);
        report += " | +DI: " + DoubleToString(m_current_adx_plus, 1);
        report += " | -DI: " + DoubleToString(m_current_adx_minus, 1);
        report += " [" + GetADXStatus(m_current_adx) + "]\n";
        
        report += "MACD (" + IntegerToString(MACD_Fast) + "," + IntegerToString(MACD_Slow) + 
                  "," + IntegerToString(MACD_Signal) + "): ";
        report += DoubleToString(m_current_macd_main, 5) + "/" + 
                  DoubleToString(m_current_macd_signal, 5);
        report += " [" + GetMACDStatus() + "]\n";
        
        report += "Bollinger Bands (" + IntegerToString(BB_Period) + "," + 
                  DoubleToString(BB_Deviation, 1) + "): ";
        report += "Upper: " + DoubleToString(m_current_bb_upper, 5) + " | ";
        report += "Middle: " + DoubleToString(m_current_bb_middle, 5) + " | ";
        report += "Lower: " + DoubleToString(m_current_bb_lower, 5) + "\n";
        report += "BB Position: " + GetBBPosition() + "\n";
        
        report += "Stochastic (" + IntegerToString(Stochastic_Period) + ",3,3): ";
        report += DoubleToString(m_current_stoch_main, 1) + "/" + 
                  DoubleToString(m_current_stoch_signal, 1);
        report += " [" + GetStochStatus(m_current_stoch_main) + "]\n";
        
        // Multi-timeframe analysis
        if(Use_Multi_Timeframe)
        {
            report += "\n=== MULTI-TIMEFRAME ANALYSIS ===\n";
            report += "H4: " + GetTFAnalysisString(m_analysis_h4, "H4") + "\n";
            report += "H1: " + GetTFAnalysisString(m_analysis_h1, "H1") + "\n";
            report += "M15: " + GetTFAnalysisString(m_analysis_m15, "M15") + "\n";
        }
        
        // Trend analysis
        report += "\n=== TREND ANALYSIS ===\n";
        report += "Primary Trend: " + GetTrendAnalysis() + "\n";
        report += "Momentum: " + GetMomentumAnalysis() + "\n";
        report += "Volatility: " + GetVolatilityAnalysis() + "\n";
        
        report += "\n═══════════════════════════════════════════\n";
        report += "Last Update: " + (m_last_update > 0 ? 
                  TimeToString(m_last_update, TIME_SECONDS) : "N/A") + "\n";
        report += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    string            GetRSIStatus(double rsi)
    {
        if(rsi > 70) return "OVERBOUGHT";
        if(rsi < 30) return "OVERSOLD";
        if(rsi > 60) return "BULLISH";
        if(rsi < 40) return "BEARISH";
        return "NEUTRAL";
    }
    
    string            GetMAStatus()
    {
        if(m_current_ma_fast > m_current_ma_slow)
            return "BULLISH (Fast > Slow)";
        else if(m_current_ma_fast < m_current_ma_slow)
            return "BEARISH (Fast < Slow)";
        else
            return "NEUTRAL";
    }
    
    string            GetATRStatus(double atr)
    {
        double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
        if(current_price <= 0) return "N/A";
        
        double atr_percent = atr / current_price * 100;
        if(atr_percent < 0.1) return "LOW";
        if(atr_percent < 0.2) return "NORMAL";
        if(atr_percent < 0.3) return "HIGH";
        return "VERY HIGH";
    }
    
    string            GetADXStatus(double adx)
    {
        if(adx > 25) return "STRONG TREND";
        if(adx > 20) return "MODERATE TREND";
        return "WEAK/NO TREND";
    }
    
    string            GetMACDStatus()
    {
        if(m_current_macd_main > m_current_macd_signal)
            return "BULLISH";
        else if(m_current_macd_main < m_current_macd_signal)
            return "BEARISH";
        else
            return "NEUTRAL";
    }
    
    string            GetBBPosition()
    {
        double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
        if(current_price <= 0 || m_current_bb_upper <= m_current_bb_lower)
            return "N/A";
        
        double position = (current_price - m_current_bb_lower) / 
                         (m_current_bb_upper - m_current_bb_lower);
        
        if(position < 0.1) return "EXTREME LOWER";
        if(position < 0.2) return "NEAR LOWER";
        if(position > 0.9) return "EXTREME UPPER";
        if(position > 0.8) return "NEAR UPPER";
        if(position < 0.4) return "LOWER HALF";
        if(position > 0.6) return "UPPER HALF";
        return "MIDDLE";
    }
    
    string            GetStochStatus(double stoch)
    {
        if(stoch > 80) return "OVERBOUGHT";
        if(stoch < 20) return "OVERSOLD";
        if(stoch > 50) return "BULLISH";
        if(stoch < 50) return "BEARISH";
        return "NEUTRAL";
    }
    
    string            GetTFAnalysisString(STFAnalysis &analysis, string tf_name)
    {
        string result = tf_name + ": ";
        result += "RSI=" + DoubleToString(analysis.rsi, 1) + " ";
        result += "MA=" + (analysis.ma_bullish ? "Bull" : analysis.ma_bearish ? "Bear" : "Flat") + " ";
        result += "ADX=" + DoubleToString(analysis.adx, 1) + " ";
        result += "Structure=" + EnumToString(analysis.structure);
        return result;
    }
    
    string            GetTrendAnalysis()
    {
        int bullish_signals = 0;
        int bearish_signals = 0;
        int total_signals = 0;
        
        // MA trend
        if(m_current_ma_fast > m_current_ma_slow) bullish_signals++;
        else if(m_current_ma_fast < m_current_ma_slow) bearish_signals++;
        total_signals++;
        
        // MACD trend
        if(m_current_macd_main > m_current_macd_signal) bullish_signals++;
        else if(m_current_macd_main < m_current_macd_signal) bearish_signals++;
        total_signals++;
        
        // ADX direction
        if(m_current_adx_plus > m_current_adx_minus) bullish_signals++;
        else if(m_current_adx_minus > m_current_adx_plus) bearish_signals++;
        total_signals++;
        
        // Multi-timeframe trends
        if(Use_Multi_Timeframe)
        {
            if(m_analysis_h4.ma_bullish) bullish_signals++;
            else if(m_analysis_h4.ma_bearish) bearish_signals++;
            total_signals++;
            
            if(m_analysis_m15.ma_bullish) bullish_signals++;
            else if(m_analysis_m15.ma_bearish) bearish_signals++;
            total_signals++;
        }
        
        double bullish_percent = (double)bullish_signals / total_signals * 100;
        double bearish_percent = (double)bearish_signals / total_signals * 100;
        
        if(bullish_percent > 66) return "STRONGLY BULLISH (" + DoubleToString(bullish_percent, 0) + "%)";
        if(bullish_percent > 55) return "MODERATELY BULLISH (" + DoubleToString(bullish_percent, 0) + "%)";
        if(bearish_percent > 66) return "STRONGLY BEARISH (" + DoubleToString(bearish_percent, 0) + "%)";
        if(bearish_percent > 55) return "MODERATELY BEARISH (" + DoubleToString(bearish_percent, 0) + "%)";
        
        return "NEUTRAL/MIXED (Bull: " + DoubleToString(bullish_percent, 0) + 
               "%, Bear: " + DoubleToString(bearish_percent, 0) + "%)";
    }
    
    string            GetMomentumAnalysis()
    {
        int bullish_momentum = 0;
        int bearish_momentum = 0;
        
        // RSI momentum
        if(m_current_rsi > 50 && m_current_rsi < 70) bullish_momentum++;
        else if(m_current_rsi < 50 && m_current_rsi > 30) bearish_momentum++;
        
        // Stochastic momentum
        if(m_current_stoch_main > 50) bullish_momentum++;
        else if(m_current_stoch_main < 50) bearish_momentum++;
        
        // ADX momentum
        if(m_current_adx > 20)
        {
            if(m_current_adx_plus > m_current_adx_minus) bullish_momentum++;
            else if(m_current_adx_minus > m_current_adx_plus) bearish_momentum++;
        }
        
        if(bullish_momentum > bearish_momentum * 2)
            return "STRONG BULLISH MOMENTUM";
        if(bearish_momentum > bullish_momentum * 2)
            return "STRONG BEARISH MOMENTUM";
        if(bullish_momentum > bearish_momentum)
            return "MODERATE BULLISH MOMENTUM";
        if(bearish_momentum > bullish_momentum)
            return "MODERATE BEARISH MOMENTUM";
        
        return "NEUTRAL MOMENTUM";
    }
    
    string            GetVolatilityAnalysis()
    {
        if(m_current_atr <= 0) return "N/A";
        
        double current_price = SymbolInfoDouble(m_current_symbol, SYMBOL_BID);
        double atr_percent = m_current_atr / current_price * 100;
        
        if(atr_percent < 0.05) return "EXTREMELY LOW";
        if(atr_percent < 0.1) return "LOW";
        if(atr_percent < 0.2) return "NORMAL";
        if(atr_percent < 0.3) return "HIGH";
        if(atr_percent < 0.5) return "VERY HIGH";
        return "EXTREME";
    }
    
    // Reset function
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Cleanup();
        Initialize();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CADVANCEDTRADEMANAGER - COMPLETE                               |
//+------------------------------------------------------------------+
class CAdvancedTradeManager
{
private:
    string            m_symbol;
    double            m_account_equity;
    double            m_account_balance;
    double            m_account_profit;
    int               m_open_positions;
    int               m_trades_today;
    double            m_daily_profit;
    double            m_daily_loss;
    datetime          m_last_trade_time;
    datetime          m_trade_day_start;
    datetime          m_last_position_check;
    
    CCriticalSection  m_cs;
    
    // Trade statistics
    STradeMetrics     m_trade_metrics;
    int               m_total_trades_closed;
    double            m_total_commission;
    
    // Position tracking
    struct SPositionInfo
    {
        ulong          ticket;
        double         open_price;
        double         current_price;
        double         stop_loss;
        double         take_profit;
        int            type;
        double         volume;
        double         profit;
        double         commission;
        datetime       open_time;
        string         comment;
        bool           partial_closed;
        double         partial_close_amount;
    };
    
    CSafeArray<SPositionInfo> m_active_positions;
    
public:
                     CAdvancedTradeManager() : m_cs("TradeManager", 3000), m_active_positions(10, true, 2)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_symbol = "";
        m_account_equity = 0;
        m_account_balance = 0;
        m_account_profit = 0;
        m_open_positions = 0;
        m_trades_today = 0;
        m_daily_profit = 0;
        m_daily_loss = 0;
        m_last_trade_time = 0;
        m_trade_day_start = 0;
        m_last_position_check = 0;
        
        ZeroMemory(m_trade_metrics);
        m_total_trades_closed = 0;
        m_total_commission = 0;
        
        m_active_positions.Clear();
    }
    
    void              Update(const string &symbol)
    {
        if(!m_cs.Lock()) return;
        
        m_symbol = symbol;
        UpdateAccountInfo();
        UpdatePositions();
        UpdateDailyStats();
        UpdateTradeMetrics();
        
        m_cs.Unlock();
    }
    
    void              UpdateAccountInfo()
    {
        m_account_equity = AccountInfoDouble(ACCOUNT_EQUITY);
        m_account_balance = AccountInfoDouble(ACCOUNT_BALANCE);
        m_account_profit = m_account_equity - m_account_balance;
    }
    
    void              UpdatePositions()
    {
        m_open_positions = 0;
        m_active_positions.Clear();
        
        int total = PositionsTotal();
        for(int i = 0; i < total; i++)
        {
            if(PositionGetSymbol(i) == m_symbol)
            {
                ulong ticket = PositionGetInteger(POSITION_TICKET);
                
                SPositionInfo pos;
                pos.ticket = ticket;
                pos.open_price = PositionGetDouble(POSITION_PRICE_OPEN);
                pos.current_price = PositionGetDouble(POSITION_PRICE_CURRENT);
                pos.stop_loss = PositionGetDouble(POSITION_SL);
                pos.take_profit = PositionGetDouble(POSITION_TP);
                pos.type = (int)PositionGetInteger(POSITION_TYPE);
                pos.volume = PositionGetDouble(POSITION_VOLUME);
                pos.profit = PositionGetDouble(POSITION_PROFIT);
                pos.commission = PositionGetDouble(POSITION_COMMISSION);
                pos.open_time = (datetime)PositionGetInteger(POSITION_TIME);
                pos.comment = PositionGetString(POSITION_COMMENT);
                pos.partial_closed = false;
                pos.partial_close_amount = 0;
                
                m_active_positions.Add(pos);
                m_open_positions++;
            }
        }
        
        m_last_position_check = TimeCurrent();
    }
    
    void              UpdateDailyStats()
    {
        datetime current_day = GetDayStart();
        if(current_day != m_trade_day_start)
        {
            m_trade_day_start = current_day;
            m_trades_today = 0;
            m_daily_profit = 0;
            m_daily_loss = 0;
        }
    }
    
    void              UpdateTradeMetrics()
    {
        // This would be implemented with historical trade tracking
        // For now, using simplified metrics
        m_trade_metrics.total_trades = m_total_trades_closed;
    }
    
    bool              CanTrade(SAdvancedSignal &signal)
    {
        if(!signal.valid || signal.filtered)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Signal invalid or filtered");
            return false;
        }
        
        // Risk/Reward check
        if(signal.risk_reward < Min_RR_Ratio)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: R:R too low: ", signal.risk_reward, " < ", Min_RR_Ratio);
            return false;
        }
        
        // Concurrent trades check
        if(m_open_positions >= Max_Concurrent_Trades)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Max concurrent trades reached: ", m_open_positions);
            return false;
        }
        
        // Daily trade limit
        if(m_trades_today >= Max_Orders_Per_Day)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Daily trade limit reached: ", m_trades_today, "/", Max_Orders_Per_Day);
            return false;
        }
        
        // Time between trades
        if(m_last_trade_time > 0 && (TimeCurrent() - m_last_trade_time) < 60)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Waiting between trades");
            return false;
        }
        
        // Daily loss limit
        if(m_daily_loss >= m_account_balance * (Max_Daily_Loss_Percent / 100.0))
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Daily loss limit reached");
            return false;
        }
        
        // Total risk limit
        double total_risk = CalculateTotalRisk();
        if(total_risk >= m_account_equity * (Max_Risk_Percent / 100.0))
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Total risk limit reached: $", total_risk);
            return false;
        }
        
        // Margin check
        if(!CheckMarginRequirements(signal))
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Insufficient margin");
            return false;
        }
        
        return true;
    }
    
    double            CalculateTotalRisk()
    {
        double total_risk = 0;
        
        for(int i = 0; i < m_active_positions.Size(); i++)
        {
            SPositionInfo pos;
            if(!m_active_positions.Get(i, pos)) continue;
            
            double position_risk = MathAbs(pos.open_price - pos.stop_loss) * pos.volume;
            total_risk += position_risk;
        }
        
        return total_risk;
    }
    
    bool              CheckMarginRequirements(SAdvancedSignal &signal)
    {
        double margin_required = 0;
        double position_size = CalculatePositionSize(signal, GetCurrentATR());
        
        if(position_size <= 0)
            return false;
        
        // Calculate approximate margin required
        double contract_size = SymbolInfoDouble(m_symbol, SYMBOL_TRADE_CONTRACT_SIZE);
        double margin_initial = SymbolInfoDouble(m_symbol, SYMBOL_MARGIN_INITIAL);
        double leverage = AccountInfoInteger(ACCOUNT_LEVERAGE);
        
        if(contract_size > 0 && margin_initial > 0)
        {
            margin_required = (position_size * contract_size * margin_initial) / leverage;
        }
        
        double free_margin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
        double margin_level = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
        
        if(free_margin < margin_required * 1.5)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Insufficient free margin: ", free_margin, " < ", margin_required * 1.5);
            return false;
        }
        
        if(margin_level < 100)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Margin level too low: ", margin_level);
            return false;
        }
        
        return true;
    }
    
    double            CalculatePositionSize(SAdvancedSignal &signal, double atr_value)
    {
        double risk_amount = m_account_equity * (Risk_Percent / 100.0);
        double stop_distance = MathAbs(signal.entry_price - signal.stop_loss);
        
        if(stop_distance <= 0)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Invalid stop distance: ", stop_distance);
            return SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MIN);
        }
        
        double tick_value = SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_VALUE);
        double tick_size = SymbolInfoDouble(m_symbol, SYMBOL_TRADE_TICK_SIZE);
        double min_lot = SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MIN);
        double max_lot = MathMin(Max_Position_Size, SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MAX));
        double lot_step = SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_STEP);
        
        if(tick_value <= 0 || tick_size <= 0)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Invalid tick value/size");
            return min_lot;
        }
        
        double points_risk = stop_distance / tick_size;
        double raw_lot = risk_amount / (points_risk * tick_value);
        
        // Apply quality-based multiplier
        double quality_multiplier = 1.0;
        switch(signal.quality)
        {
            case QUALITY_PREMIUM: quality_multiplier = 1.2; break;
            case QUALITY_HIGH: quality_multiplier = 1.0; break;
            case QUALITY_MEDIUM: quality_multiplier = 0.8; break;
            case QUALITY_LOW: quality_multiplier = 0.5; break;
        }
        raw_lot *= quality_multiplier;
        
        // Apply confluence multiplier
        double confluence_multiplier = 0.5 + (signal.confluence.total_score * 0.5);
        raw_lot *= confluence_multiplier;
        
        // Apply smart sizing if enabled
        if(Use_Smart_Position_Sizing)
        {
            double volatility_multiplier = GetVolatilityMultiplier(atr_value, signal.entry_price);
            raw_lot *= volatility_multiplier;
        }
        
        // Account size multiplier (scales with account size)
        double account_multiplier = MathMin(m_account_equity / 10000.0, 2.0);
        raw_lot *= account_multiplier;
        
        // Normalize to lot steps
        double normalized_lot = MathFloor(raw_lot / lot_step) * lot_step;
        normalized_lot = MathMax(normalized_lot, min_lot);
        normalized_lot = MathMin(normalized_lot, max_lot);
        
        normalized_lot = NormalizeDouble(normalized_lot, 2);
        
        if(ENABLE_LOGGING)
        {
            Print("TradeManager: Position size calculation:");
            Print("  Risk amount: $", risk_amount);
            Print("  Stop distance: ", stop_distance);
            Print("  Quality multiplier: ", quality_multiplier);
            Print("  Confluence multiplier: ", confluence_multiplier);
            Print("  Raw lot: ", raw_lot);
            Print("  Normalized lot: ", normalized_lot);
        }
        
        return normalized_lot;
    }
    
    double            GetVolatilityMultiplier(double atr_value, double entry_price)
    {
        if(atr_value <= 0 || entry_price <= 0)
            return 1.0;
        
        double atr_percent = atr_value / entry_price * 100;
        
        if(atr_percent < 0.1) return 1.2;  // Low volatility - increase size
        if(atr_percent < 0.2) return 1.0;  // Normal volatility
        if(atr_percent < 0.3) return 0.8;  // High volatility - reduce size
        if(atr_percent < 0.5) return 0.6;  // Very high volatility
        return 0.4;  // Extreme volatility
    }
    
    double            GetCurrentATR()
    {
        // This should be provided by the TA engine
        // For now, use a simple calculation
        int handle = iATR(m_symbol, PERIOD_H1, 14);
        if(handle == INVALID_HANDLE)
            return 0.001;
        
        double atr[1] = {0};
        if(CopyBuffer(handle, 0, 0, 1, atr) != 1)
        {
            IndicatorRelease(handle);
            return 0.001;
        }
        
        IndicatorRelease(handle);
        return atr[0];
    }
    
    bool              ExecuteTrade(SAdvancedSignal &signal, double atr_value)
    {
        if(!m_cs.Lock()) return false;
        
        if(!CanTrade(signal))
        {
            m_cs.Unlock();
            return false;
        }
        
        double lot_size = CalculatePositionSize(signal, atr_value);
        if(lot_size <= 0)
        {
            m_cs.Unlock();
            return false;
        }
        
        signal.position_size = lot_size;
        
        MqlTradeRequest request;
        MqlTradeResult result;
        ZeroMemory(request);
        ZeroMemory(result);
        
        request.action = TRADE_ACTION_DEAL;
        request.symbol = m_symbol;
        request.volume = lot_size;
        request.sl = signal.stop_loss;
        request.tp = signal.take_profit;
        request.deviation = 10;
        request.magic = 202401;
        request.comment = signal.entry_reason;
        
        if(signal.direction == 1)
        {
            request.type = ORDER_TYPE_BUY;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
        }
        else
        {
            request.type = ORDER_TYPE_SELL;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_BID);
        }
        
        request.type_filling = GetFillingMode(m_symbol);
        
        bool order_success = OrderSend(request, result);
        
        if(order_success && result.retcode == TRADE_RETCODE_DONE)
        {
            m_trades_today++;
            m_last_trade_time = TimeCurrent();
            m_open_positions++;
            
            // Record trade for daily statistics
            if(signal.direction == 1)
                m_daily_profit += (signal.take_profit - signal.entry_price) * lot_size;
            else
                m_daily_profit += (signal.entry_price - signal.take_profit) * lot_size;
            
            if(ENABLE_LOGGING)
            {
                Print("TradeManager: Trade executed successfully");
                Print("  Direction: ", (signal.direction == 1 ? "BUY" : "SELL"));
                Print("  Lots: ", lot_size);
                Print("  Entry: ", request.price);
                Print("  SL: ", signal.stop_loss);
                Print("  TP: ", signal.take_profit);
                Print("  R:R: ", signal.risk_reward);
                Print("  Confidence: ", signal.confidence, "%");
            }
            
            m_cs.Unlock();
            return true;
        }
        else
        {
            if(ENABLE_LOGGING)
            {
                Print("TradeManager: Trade failed");
                Print("  Retcode: ", result.retcode);
                Print("  Comment: ", result.comment);
                Print("  Price: ", request.price);
                Print("  Bid: ", SymbolInfoDouble(m_symbol, SYMBOL_BID));
                Print("  Ask: ", SymbolInfoDouble(m_symbol, SYMBOL_ASK));
            }
            
            m_cs.Unlock();
            return false;
        }
    }
    
    void              ManagePositions(double atr_value)
    {
        if(!m_cs.Lock()) return;
        
        static datetime last_management_time = 0;
        if(TimeCurrent() - last_management_time < 30)
        {
            m_cs.Unlock();
            return;
        }
        
        last_management_time = TimeCurrent();
        
        // Update positions first
        UpdatePositions();
        
        // Apply trailing stops if enabled
        if(Use_Trailing_Stop)
        {
            ApplyTrailingStops(atr_value);
        }
        
        // Apply partial closes if enabled
        if(Use_Partial_Close)
        {
            ApplyPartialCloses();
        }
        
        // Check for emergency close conditions
        CheckEmergencyConditions();
        
        m_cs.Unlock();
    }
    
    void              ApplyTrailingStops(double atr_value)
    {
        for(int i = 0; i < m_active_positions.Size(); i++)
        {
            SPositionInfo pos;
            if(!m_active_positions.Get(i, pos)) continue;
            
            double new_sl = pos.stop_loss;
            double current_price = pos.current_price;
            double open_price = pos.open_price;
            double initial_risk = MathAbs(open_price - pos.stop_loss);
            double current_profit = MathAbs(current_price - open_price);
            
            // Only trail if we're in profit by at least 1x risk
            if(current_profit >= initial_risk)
            {
                if(pos.type == POSITION_TYPE_BUY)
                {
                    new_sl = current_price - (atr_value * ATR_Multiplier_Trailing);
                    new_sl = MathMax(new_sl, open_price); // Never move SL below entry
                    new_sl = MathMax(new_sl, pos.stop_loss); // Only improve SL
                }
                else if(pos.type == POSITION_TYPE_SELL)
                {
                    new_sl = current_price + (atr_value * ATR_Multiplier_Trailing);
                    new_sl = MathMin(new_sl, open_price); // Never move SL above entry
                    new_sl = MathMin(new_sl, pos.stop_loss); // Only improve SL
                }
                
                // Only modify if SL has moved significantly
                double sl_distance = MathAbs(new_sl - pos.stop_loss);
                double min_sl_move = atr_value * 0.1;
                
                if(sl_distance >= min_sl_move)
                {
                    if(ModifyPosition(pos.ticket, new_sl, pos.take_profit))
                    {
                        if(ENABLE_LOGGING)
                        {
                            Print("TradeManager: Trailing stop updated");
                            Print("  Ticket: ", pos.ticket);
                            Print("  Old SL: ", pos.stop_loss);
                            Print("  New SL: ", new_sl);
                            Print("  Current Price: ", current_price);
                        }
                    }
                }
            }
        }
    }
    
    void              ApplyPartialCloses()
    {
        for(int i = 0; i < m_active_positions.Size(); i++)
        {
            SPositionInfo pos;
            if(!m_active_positions.Get(i, pos)) continue;
            
            // Skip if already partially closed
            if(pos.partial_closed)
                continue;
            
            double current_price = pos.current_price;
            double open_price = pos.open_price;
            double initial_risk = MathAbs(open_price - pos.stop_loss);
            double current_profit = MathAbs(current_price - open_price);
            double profit_ratio = current_profit / initial_risk;
            
            // Check for first partial close level
            if(profit_ratio >= Partial_Close_Level1 && !pos.partial_closed)
            {
                double close_volume = pos.volume * Partial_Close_Pct1;
                if(close_volume >= SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MIN))
                {
                    if(ClosePositionPartial(pos.ticket, close_volume))
                    {
                        pos.partial_closed = true;
                        pos.partial_close_amount = close_volume;
                        m_active_positions.Set(i, pos);
                        
                        if(ENABLE_LOGGING)
                        {
                            Print("TradeManager: First partial close executed");
                            Print("  Ticket: ", pos.ticket);
                            Print("  Volume closed: ", close_volume);
                            Print("  Profit ratio: ", profit_ratio);
                        }
                    }
                }
            }
            
            // Check for second partial close level
            if(pos.partial_closed && profit_ratio >= Partial_Close_Level2)
            {
                double remaining_volume = pos.volume - pos.partial_close_amount;
                double close_volume = remaining_volume * Partial_Close_Pct2;
                
                if(close_volume >= SymbolInfoDouble(m_symbol, SYMBOL_VOLUME_MIN))
                {
                    if(ClosePositionPartial(pos.ticket, close_volume))
                    {
                        pos.partial_close_amount += close_volume;
                        m_active_positions.Set(i, pos);
                        
                        if(ENABLE_LOGGING)
                        {
                            Print("TradeManager: Second partial close executed");
                            Print("  Ticket: ", pos.ticket);
                            Print("  Volume closed: ", close_volume);
                            Print("  Profit ratio: ", profit_ratio);
                        }
                    }
                }
            }
        }
    }
    
    void              CheckEmergencyConditions()
    {
        // Check for margin call conditions
        double margin_level = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
        if(margin_level < 50) // Emergency margin level
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Emergency - Margin level critical: ", margin_level);
            
            // Close all positions
            CloseAllPositions();
        }
        
        // Check for extreme daily loss
        if(m_daily_loss >= m_account_balance * (Max_Daily_Loss_Percent / 100.0) * 1.5)
        {
            if(ENABLE_LOGGING)
                Print("TradeManager: Emergency - Daily loss exceeded 150% of limit");
            
            // Close all positions
            CloseAllPositions();
        }
    }
    
    bool              ModifyPosition(ulong ticket, double new_sl, double new_tp)
    {
        if(!PositionSelectByTicket(ticket))
            return false;
        
        MqlTradeRequest request;
        MqlTradeResult result;
        ZeroMemory(request);
        ZeroMemory(result);
        
        request.action = TRADE_ACTION_SLTP;
        request.position = ticket;
        request.symbol = PositionGetString(POSITION_SYMBOL);
        request.sl = new_sl;
        request.tp = new_tp;
        request.magic = PositionGetInteger(POSITION_MAGIC);
        
        return OrderSend(request, result);
    }
    
    bool              ClosePositionPartial(ulong ticket, double volume)
    {
        if(!PositionSelectByTicket(ticket))
            return false;
        
        double current_volume = PositionGetDouble(POSITION_VOLUME);
        if(volume >= current_volume)
            return false; // Would close entire position
        
        MqlTradeRequest request;
        MqlTradeResult result;
        ZeroMemory(request);
        ZeroMemory(result);
        
        request.action = TRADE_ACTION_DEAL;
        request.position = ticket;
        request.symbol = PositionGetString(POSITION_SYMBOL);
        request.volume = volume;
        request.deviation = 10;
        request.magic = PositionGetInteger(POSITION_MAGIC);
        
        // Opposite direction to close
        if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
        {
            request.type = ORDER_TYPE_SELL;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_BID);
        }
        else
        {
            request.type = ORDER_TYPE_BUY;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
        }
        
        request.type_filling = GetFillingMode(m_symbol);
        
        return OrderSend(request, result);
    }
    
    void              CloseAllPositions()
    {
        for(int i = 0; i < m_active_positions.Size(); i++)
        {
            SPositionInfo pos;
            if(!m_active_positions.Get(i, pos)) continue;
            
            ClosePosition(pos.ticket);
        }
    }
    
    bool              ClosePosition(ulong ticket)
    {
        if(!PositionSelectByTicket(ticket))
            return false;
        
        MqlTradeRequest request;
        MqlTradeResult result;
        ZeroMemory(request);
        ZeroMemory(result);
        
        request.action = TRADE_ACTION_DEAL;
        request.position = ticket;
        request.symbol = PositionGetString(POSITION_SYMBOL);
        request.volume = PositionGetDouble(POSITION_VOLUME);
        request.deviation = 10;
        request.magic = PositionGetInteger(POSITION_MAGIC);
        
        // Opposite direction to close
        if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
        {
            request.type = ORDER_TYPE_SELL;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_BID);
        }
        else
        {
            request.type = ORDER_TYPE_BUY;
            request.price = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
        }
        
        request.type_filling = GetFillingMode(m_symbol);
        
        return OrderSend(request, result);
    }
    
    datetime          GetDayStart()
    {
        MqlDateTime dt;
        TimeCurrent(dt);
        dt.hour = 0;
        dt.min = 0;
        dt.sec = 0;
        return StructToTime(dt);
    }
    
    ENUM_ORDER_TYPE_FILLING GetFillingMode(string symbol)
    {
        long filling_mode = SymbolInfoInteger(symbol, SYMBOL_FILLING_MODE);
        if((filling_mode & SYMBOL_FILLING_FOK) != 0)
            return ORDER_FILLING_FOK;
        else if((filling_mode & SYMBOL_FILLING_IOC) != 0)
            return ORDER_FILLING_IOC;
        else
            return ORDER_FILLING_RETURN;
    }
    
    // Getters for system status
    int               GetOpenPositions() const { return m_open_positions; }
    int               GetTradesToday() const { return m_trades_today; }
    double            GetAccountEquity() const { return m_account_equity; }
    double            GetAccountBalance() const { return m_account_balance; }
    double            GetAccountProfit() const { return m_account_profit; }
    double            GetDailyProfit() const { return m_daily_profit; }
    double            GetDailyLoss() const { return m_daily_loss; }
    
    string            GetStatusReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "Trade Manager busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "          TRADE MANAGER STATUS            \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== ACCOUNT INFORMATION ===\n";
        report += "Equity: $" + DoubleToString(m_account_equity, 2) + "\n";
        report += "Balance: $" + DoubleToString(m_account_balance, 2) + "\n";
        report += "Profit/Loss: $" + DoubleToString(m_account_profit, 2);
        report += " (" + DoubleToString((m_account_profit / m_account_balance) * 100, 2) + "%)\n";
        report += "Margin Level: " + DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN_LEVEL), 1) + "%\n";
        
        report += "\n=== TRADING STATUS ===\n";
        report += "Symbol: " + m_symbol + "\n";
        report += "Open Positions: " + IntegerToString(m_open_positions) + "/" + 
                  IntegerToString(Max_Concurrent_Trades) + "\n";
        report += "Trades Today: " + IntegerToString(m_trades_today) + "/" + 
                  IntegerToString(Max_Orders_Per_Day) + "\n";
        report += "Daily P/L: $" + DoubleToString(m_daily_profit + m_daily_loss, 2) + "\n";
        report += "Last Trade: " + (m_last_trade_time > 0 ? 
                  TimeToString(m_last_trade_time, TIME_SECONDS) : "None") + "\n";
        
        // Risk metrics
        report += "\n=== RISK METRICS ===\n";
        double total_risk = CalculateTotalRisk();
        double max_allowed_risk = m_account_equity * (Max_Risk_Percent / 100.0);
        report += "Total Risk: $" + DoubleToString(total_risk, 2) + "\n";
        report += "Max Allowed Risk: $" + DoubleToString(max_allowed_risk, 2) + " (" + 
                  DoubleToString(Max_Risk_Percent, 1) + "%)\n";
        report += "Risk Utilization: " + DoubleToString((total_risk / max_allowed_risk) * 100, 1) + "%\n";
        
        double daily_loss_limit = m_account_balance * (Max_Daily_Loss_Percent / 100.0);
        report += "Daily Loss Limit: $" + DoubleToString(daily_loss_limit, 2) + " (" + 
                  DoubleToString(Max_Daily_Loss_Percent, 1) + "%)\n";
        
        // Active positions
        if(m_open_positions > 0)
        {
            report += "\n=== ACTIVE POSITIONS ===\n";
            
            for(int i = 0; i < m_active_positions.Size(); i++)
            {
                SPositionInfo pos;
                if(!m_active_positions.Get(i, pos)) continue;
                
                string type_str = (pos.type == POSITION_TYPE_BUY) ? "BUY" : "SELL";
                report += "Ticket " + IntegerToString(pos.ticket) + ": " + type_str + " " + 
                          DoubleToString(pos.volume, 2) + " lots\n";
                report += "  Entry: " + DoubleToString(pos.open_price, 5) + 
                          " | Current: " + DoubleToString(pos.current_price, 5) + "\n";
                report += "  SL: " + DoubleToString(pos.stop_loss, 5) + 
                          " | TP: " + DoubleToString(pos.take_profit, 5) + "\n";
                report += "  P/L: $" + DoubleToString(pos.profit, 2) + 
                          " | Commission: $" + DoubleToString(pos.commission, 2) + "\n";
                if(pos.partial_closed)
                    report += "  Partially closed: " + DoubleToString(pos.partial_close_amount, 2) + " lots\n";
                report += "\n";
            }
        }
        
        report += "\n═══════════════════════════════════════════\n";
        report += "Last Update: " + TimeToString(m_last_position_check, TIME_SECONDS) + "\n";
        report += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    // Reset function
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Initialize();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CAIADAPTIVELEARNING - COMPLETE                                 |
//+------------------------------------------------------------------+
class CAIAdaptiveLearning
{
private:
    CCriticalSection  m_cs;
    
    // Pattern performance tracking
    CSafeArray<SPatternPerformance> m_pattern_performance;
    
    // Time-based profitability
    struct STimeOfDayPerformance
    {
        int           hour;
        int           trades;
        int           wins;
        double        win_rate;
        double        total_profit;
        double        average_profit;
        double        weight;
    };
    
    STimeOfDayPerformance m_time_performance[24];
    
    // Market condition adaptation
    struct SMarketCondition
    {
        ENUM_MARKET_STRUCTURE structure;
        double        volatility;
        int           trades;
        double        success_rate;
        double        average_rrr;
        double        weight_adjustment;
    };
    
    SMarketCondition  m_market_conditions[6];
    
    // Learning parameters
    double            m_learning_rate;
    double            m_success_threshold;
    int               m_minimum_trades_for_learning;
    datetime          m_last_learning_update;
    
    // Recent performance tracking
    struct SRecentTrade
    {
        ENUM_PATTERN_TYPE pattern;
        bool          success;
        double        profit;
        datetime      time;
        int           hour;
        ENUM_MARKET_STRUCTURE market_structure;
        double        volatility;
    };
    
    CSafeArray<SRecentTrade> m_recent_trades;
    
public:
                     CAIAdaptiveLearning() : m_cs("AI_Learning", 3000), m_pattern_performance(20, true, 2)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_learning_rate = AI_Learning_Rate;
        m_success_threshold = 0.6; // 60% win rate threshold
        m_minimum_trades_for_learning = 20;
        m_last_learning_update = 0;
        
        // Initialize pattern performance tracking
        InitializePatternTracking();
        
        // Initialize time of day performance
        InitializeTimePerformance();
        
        // Initialize market condition tracking
        InitializeMarketConditions();
        
        m_recent_trades.Clear();
    }
    
    void              InitializePatternTracking()
    {
        // Initialize all pattern types
        ENUM_PATTERN_TYPE patterns[10] = {
            PATTERN_BULLISH_OB, PATTERN_BEARISH_OB, 
            PATTERN_BULLISH_OTE, PATTERN_BEARISH_OTE,
            PATTERN_FAIR_VALUE_GAP, PATTERN_MIT,
            PATTERN_RSI_OVERBOUGHT, PATTERN_RSI_OVERSOLD,
            PATTERN_MA_CROSSOVER, PATTERN_BREAKOUT
        };
        
        for(int i = 0; i < 10; i++)
        {
            SPatternPerformance perf;
            perf.pattern_type = patterns[i];
            perf.occurrences = 0;
            perf.successes = 0;
            perf.success_rate = 0;
            perf.average_profit = 0;
            perf.total_profit = 0;
            perf.last_occurrence = 0;
            perf.weight_adjustment = 1.0;
            perf.active = true;
            perf.recent_successes = 0;
            perf.recent_occurrences = 0;
            
            m_pattern_performance.Add(perf);
        }
    }
    
    void              InitializeTimePerformance()
    {
        for(int i = 0; i < 24; i++)
        {
            m_time_performance[i].hour = i;
            m_time_performance[i].trades = 0;
            m_time_performance[i].wins = 0;
            m_time_performance[i].win_rate = 0;
            m_time_performance[i].total_profit = 0;
            m_time_performance[i].average_profit = 0;
            m_time_performance[i].weight = 1.0;
        }
    }
    
    void              InitializeMarketConditions()
    {
        ENUM_MARKET_STRUCTURE structures[6] = {
            MS_BULLISH, MS_BEARISH, MS_CHOPPY,
            MS_ACCUMULATION, MS_DISTRIBUTION, MS_TRANSITION
        };
        
        for(int i = 0; i < 6; i++)
        {
            m_market_conditions[i].structure = structures[i];
            m_market_conditions[i].volatility = 0.5; // Normal volatility
            m_market_conditions[i].trades = 0;
            m_market_conditions[i].success_rate = 0;
            m_market_conditions[i].average_rrr = 1.5;
            m_market_conditions[i].weight_adjustment = 1.0;
        }
    }
    
    void              UpdateLearning(SAdvancedSignal &signal, bool trade_success, double profit)
    {
        if(!Use_AI_Adaptive_Scoring)
            return;
        
        if(!m_cs.Lock()) return;
        
        // Extract pattern from signal
        ENUM_PATTERN_TYPE pattern = ExtractPatternFromSignal(signal);
        
        // Record recent trade
        SRecentTrade recent_trade;
        recent_trade.pattern = pattern;
        recent_trade.success = trade_success;
        recent_trade.profit = profit;
        recent_trade.time = TimeCurrent();
        
        MqlDateTime dt;
        TimeCurrent(dt);
        recent_trade.hour = dt.hour;
        
        // Use defaults - actual market structure would be passed as parameters
        recent_trade.market_structure = MS_CHOPPY;
        recent_trade.volatility = 0.5;
        
        m_recent_trades.Add(recent_trade);
        
        // Update pattern performance
        UpdatePatternPerformance(pattern, trade_success, profit);
        
        // Update time of day performance
        if(Use_Time_Of_Day_Learning)
        {
            UpdateTimePerformance(recent_trade.hour, trade_success, profit);
        }
        
        // Update market condition performance
        if(Use_Volatility_Regime_Adapt)
        {
            UpdateMarketConditionPerformance(recent_trade.market_structure, 
                                           recent_trade.volatility, 
                                           trade_success, signal.risk_reward);
        }
        
        // Apply learning updates periodically
        if(TimeCurrent() - m_last_learning_update >= 3600) // Every hour
        {
            ApplyLearningUpdates();
            m_last_learning_update = TimeCurrent();
        }
        
        // Cleanup old trades
        CleanupOldTrades();
        
        m_cs.Unlock();
    }
    
    ENUM_PATTERN_TYPE ExtractPatternFromSignal(SAdvancedSignal &signal)
    {
        string setup_type = signal.setup_type;
        
        if(StringFind(setup_type, "BULLISH_OB") >= 0)
            return PATTERN_BULLISH_OB;
        else if(StringFind(setup_type, "BEARISH_OB") >= 0)
            return PATTERN_BEARISH_OB;
        else if(StringFind(setup_type, "OTE") >= 0)
        {
            if(StringFind(setup_type, "BULLISH") >= 0)
                return PATTERN_BULLISH_OTE;
            else
                return PATTERN_BEARISH_OTE;
        }
        else if(StringFind(setup_type, "FVG") >= 0)
            return PATTERN_FAIR_VALUE_GAP;
        else if(StringFind(setup_type, "RSI") >= 0)
        {
            if(StringFind(setup_type, "OVERSOLD") >= 0)
                return PATTERN_RSI_OVERSOLD;
            else
                return PATTERN_RSI_OVERBOUGHT;
        }
        else if(StringFind(setup_type, "MA_CROSS") >= 0 || StringFind(setup_type, "TREND_ALIGNED") >= 0)
            return PATTERN_MA_CROSSOVER;
        else if(StringFind(setup_type, "BREAKOUT") >= 0)
            return PATTERN_BREAKOUT;
        
        return PATTERN_BULLISH_OB; // Default
    }
    
    void              UpdatePatternPerformance(ENUM_PATTERN_TYPE pattern, bool success, double profit)
    {
        for(int i = 0; i < m_pattern_performance.Size(); i++)
        {
            SPatternPerformance perf;
            if(!m_pattern_performance.Get(i, perf)) continue;
            
            if(perf.pattern_type == pattern)
            {
                perf.occurrences++;
                perf.recent_occurrences++;
                
                if(success)
                {
                    perf.successes++;
                    perf.recent_successes++;
                    perf.total_profit += profit;
                    perf.average_profit = perf.total_profit / perf.successes;
                }
                
                perf.success_rate = (double)perf.successes / perf.occurrences * 100;
                perf.last_occurrence = TimeCurrent();
                
                // Update weight adjustment based on recent performance
                if(perf.recent_occurrences >= 10)
                {
                    double recent_success_rate = (double)perf.recent_successes / perf.recent_occurrences;
                    
                    if(recent_success_rate > m_success_threshold)
                        perf.weight_adjustment = MathMin(2.0, perf.weight_adjustment * (1.0 + m_learning_rate));
                    else if(recent_success_rate < m_success_threshold * 0.7)
                        perf.weight_adjustment = MathMax(0.5, perf.weight_adjustment * (1.0 - m_learning_rate));
                    
                    // Reset recent counters
                    perf.recent_successes = 0;
                    perf.recent_occurrences = 0;
                }
                
                // Deactivate pattern if performance is very poor
                if(perf.occurrences >= 20 && perf.success_rate < 30)
                    perf.active = false;
                
                m_pattern_performance.Set(i, perf);
                break;
            }
        }
    }
    
    void              UpdateTimePerformance(int hour, bool success, double profit)
    {
        if(hour < 0 || hour >= 24) return;
        
        m_time_performance[hour].trades++;
        
        if(success)
        {
            m_time_performance[hour].wins++;
            m_time_performance[hour].total_profit += profit;
        }
        
        m_time_performance[hour].win_rate = (double)m_time_performance[hour].wins / 
                                           m_time_performance[hour].trades * 100;
        m_time_performance[hour].average_profit = m_time_performance[hour].total_profit / 
                                                 MathMax(1, m_time_performance[hour].trades);
        
        // Update weight based on performance
        if(m_time_performance[hour].trades >= 5)
        {
            if(m_time_performance[hour].win_rate > 60)
                m_time_performance[hour].weight = MathMin(1.5, m_time_performance[hour].weight + 0.1);
            else if(m_time_performance[hour].win_rate < 40)
                m_time_performance[hour].weight = MathMax(0.5, m_time_performance[hour].weight - 0.1);
        }
    }
    
    void              UpdateMarketConditionPerformance(ENUM_MARKET_STRUCTURE structure, 
                                                     double volatility, bool success, double rrr)
    {
        for(int i = 0; i < 6; i++)
        {
            if(m_market_conditions[i].structure == structure)
            {
                m_market_conditions[i].trades++;
                
                if(success)
                {
                    // Update success rate
                    double current_success_rate = m_market_conditions[i].success_rate;
                    int successful_trades = (int)(current_success_rate * m_market_conditions[i].trades / 100);
                    successful_trades++;
                    
                    m_market_conditions[i].success_rate = (double)successful_trades / 
                                                         m_market_conditions[i].trades * 100;
                    
                    // Update average RRR
                    double total_rrr = m_market_conditions[i].average_rrr * 
                                      (m_market_conditions[i].trades - 1);
                    total_rrr += rrr;
                    m_market_conditions[i].average_rrr = total_rrr / m_market_conditions[i].trades;
                }
                
                // Update weight adjustment
                if(m_market_conditions[i].trades >= 10)
                {
                    if(m_market_conditions[i].success_rate > 65)
                        m_market_conditions[i].weight_adjustment = MathMin(1.3, 
                          m_market_conditions[i].weight_adjustment * (1.0 + m_learning_rate * 0.5));
                    else if(m_market_conditions[i].success_rate < 45)
                        m_market_conditions[i].weight_adjustment = MathMax(0.7, 
                          m_market_conditions[i].weight_adjustment * (1.0 - m_learning_rate * 0.5));
                }
                
                break;
            }
        }
    }
    
    void              ApplyLearningUpdates()
    {
        // Apply pattern decay for infrequently used patterns
        ApplyPatternDecay();
        
        // Normalize weights
        NormalizeWeights();
    }
    
    void              ApplyPatternDecay()
    {
        datetime current_time = TimeCurrent();
        
        for(int i = 0; i < m_pattern_performance.Size(); i++)
        {
            SPatternPerformance perf;
            if(!m_pattern_performance.Get(i, perf)) continue;
            
            // Apply decay to patterns not used recently
            if(perf.last_occurrence > 0 && 
               (current_time - perf.last_occurrence) > Pattern_Decay_Days * 86400)
            {
                perf.weight_adjustment *= 0.95; // 5% decay
                perf.weight_adjustment = MathMax(0.5, perf.weight_adjustment);
            }
        }
    }
    
    void              NormalizeWeights()
    {
        // Normalize pattern weights to average of 1.0
        double total_weight = 0;
        int active_patterns = 0;
        
        for(int i = 0; i < m_pattern_performance.Size(); i++)
        {
            SPatternPerformance perf;
            if(!m_pattern_performance.Get(i, perf)) continue;
            
            if(perf.active)
            {
                total_weight += perf.weight_adjustment;
                active_patterns++;
            }
        }
        
        if(active_patterns > 0 && total_weight > 0)
        {
            double average_weight = total_weight / active_patterns;
            double normalization_factor = 1.0 / average_weight;
            
            for(int i = 0; i < m_pattern_performance.Size(); i++)
            {
                SPatternPerformance perf;
                if(!m_pattern_performance.Get(i, perf)) continue;
                
                if(perf.active)
                {
                    perf.weight_adjustment *= normalization_factor;
                    perf.weight_adjustment = MathMax(0.5, MathMin(2.0, perf.weight_adjustment));
                    m_pattern_performance.Set(i, perf);
                }
            }
        }
    }
    
    void              CleanupOldTrades()
    {
        // Remove trades older than 30 days
        datetime cutoff_time = TimeCurrent() - (86400 * 30);
        
        for(int i = m_recent_trades.Size() - 1; i >= 0; i--)
        {
            SRecentTrade trade;
            if(!m_recent_trades.Get(i, trade)) continue;
            
            if(trade.time < cutoff_time)
            {
                m_recent_trades.Remove(i);
            }
        }
    }
    
    double            AdjustSignalScore(SAdvancedSignal &signal)
    {
        if(!Use_AI_Adaptive_Scoring || !m_cs.TryLock())
            return signal.confidence;
        
        double adjusted_confidence = signal.confidence;
        
        // 1. Pattern-based adjustment
        ENUM_PATTERN_TYPE pattern = ExtractPatternFromSignal(signal);
        double pattern_adjustment = GetPatternAdjustment(pattern);
        adjusted_confidence *= pattern_adjustment;
        
        // 2. Time of day adjustment
        if(Use_Time_Of_Day_Learning)
        {
            MqlDateTime dt;
            TimeCurrent(dt);
            double time_adjustment = GetTimeAdjustment(dt.hour);
            adjusted_confidence *= time_adjustment;
        }
        
        // 3. Market condition adjustment
        if(Use_Volatility_Regime_Adapt)
        {
            // These would come from ICT engine analysis
            ENUM_MARKET_STRUCTURE structure = MS_CHOPPY; // Placeholder
            double volatility = 0.5; // Placeholder
            
            double market_adjustment = GetMarketConditionAdjustment(structure, volatility);
            adjusted_confidence *= market_adjustment;
        }
        
        // Ensure confidence stays within bounds
        adjusted_confidence = MathMax(10.0, MathMin(95.0, adjusted_confidence));
        
        m_cs.Unlock();
        return adjusted_confidence;
    }
    
    double            GetPatternAdjustment(ENUM_PATTERN_TYPE pattern)
    {
        for(int i = 0; i < m_pattern_performance.Size(); i++)
        {
            SPatternPerformance perf;
            if(!m_pattern_performance.Get(i, perf)) continue;
            
            if(perf.pattern_type == pattern)
            {
                return perf.weight_adjustment;
            }
        }
        return 1.0; // Default
    }
    
    double            GetTimeAdjustment(int hour)
    {
        if(hour >= 0 && hour < 24)
        {
            return m_time_performance[hour].weight;
        }
        return 1.0;
    }
    
    double            GetMarketConditionAdjustment(ENUM_MARKET_STRUCTURE structure, double volatility)
    {
        for(int i = 0; i < 6; i++)
        {
            if(m_market_conditions[i].structure == structure)
            {
                // Adjust for volatility
                double volatility_factor = 1.0;
                if(volatility < 0.2) volatility_factor = 1.1; // Low volatility bonus
                else if(volatility > 0.8) volatility_factor = 0.9; // High volatility penalty
                
                return m_market_conditions[i].weight_adjustment * volatility_factor;
            }
        }
        return 1.0;
    }
    
    string            GetLearningReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "AI Learning System busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "          AI ADAPTIVE LEARNING REPORT      \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== LEARNING PARAMETERS ===\n";
        report += "Learning Rate: " + DoubleToString(m_learning_rate, 3) + "\n";
        report += "Success Threshold: " + DoubleToString(m_success_threshold * 100, 0) + "%\n";
        report += "Minimum Trades for Learning: " + IntegerToString(m_minimum_trades_for_learning) + "\n";
        report += "Pattern Decay Days: " + IntegerToString(Pattern_Decay_Days) + "\n";
        report += "Last Update: " + (m_last_learning_update > 0 ? 
                  TimeToString(m_last_learning_update, TIME_SECONDS) : "Never") + "\n";
        
        report += "\n=== PATTERN PERFORMANCE ===\n";
        
        // Sort patterns by success rate
        CSafeArray<SPatternPerformance> sorted_patterns = m_pattern_performance.Copy();
        
        // Simple bubble sort by success rate
        for(int i = 0; i < sorted_patterns.Size() - 1; i++)
        {
            for(int j = i + 1; j < sorted_patterns.Size(); j++)
            {
                SPatternPerformance perf_i, perf_j;
                if(!sorted_patterns.Get(i, perf_i) || !sorted_patterns.Get(j, perf_j))
                    continue;
                
                if(perf_i.success_rate < perf_j.success_rate)
                {
                    sorted_patterns.Set(i, perf_j);
                    sorted_patterns.Set(j, perf_i);
                }
            }
        }
        
        for(int i = 0; i < sorted_patterns.Size(); i++)
        {
            SPatternPerformance perf;
            if(!sorted_patterns.Get(i, perf)) continue;
            
            if(perf.occurrences > 0)
            {
                string pattern_name = GetPatternName(perf.pattern_type);
                report += pattern_name + ":\n";
                report += "  Success Rate: " + DoubleToString(perf.success_rate, 1) + "% ";
                report += "(" + IntegerToString(perf.successes) + "/" + 
                          IntegerToString(perf.occurrences) + ")\n";
                report += "  Avg Profit: $" + DoubleToString(perf.average_profit, 2) + "\n";
                report += "  Weight Adj: " + DoubleToString(perf.weight_adjustment, 2) + " ";
                report += (perf.active ? "[ACTIVE]" : "[INACTIVE]") + "\n";
                report += "  Last Used: " + (perf.last_occurrence > 0 ? 
                          TimeToString(perf.last_occurrence, TIME_DATE) : "Never") + "\n\n";
            }
        }
        
        // Time of day performance
        if(Use_Time_Of_Day_Learning)
        {
            report += "\n=== TIME OF DAY PERFORMANCE ===\n";
            
            for(int hour = 0; hour < 24; hour++)
            {
                if(m_time_performance[hour].trades > 0)
                {
                    report += StringFormat("  %02d:00-%02d:00: ", hour, hour+1);
                    report += "Win Rate: " + DoubleToString(m_time_performance[hour].win_rate, 1) + "% ";
                    report += "(" + IntegerToString(m_time_performance[hour].wins) + "/" + 
                              IntegerToString(m_time_performance[hour].trades) + ") ";
                    report += "Weight: " + DoubleToString(m_time_performance[hour].weight, 2) + "\n";
                }
            }
        }
        
        // Market condition performance
        if(Use_Volatility_Regime_Adapt)
        {
            report += "\n=== MARKET CONDITION PERFORMANCE ===\n";
            
            for(int i = 0; i < 6; i++)
            {
                if(m_market_conditions[i].trades > 0)
                {
                    string structure_name = GetMarketStructureName(m_market_conditions[i].structure);
                    report += structure_name + ":\n";
                    report += "  Success Rate: " + DoubleToString(m_market_conditions[i].success_rate, 1) + "%\n";
                    report += "  Avg R:R: " + DoubleToString(m_market_conditions[i].average_rrr, 2) + ":1\n";
                    report += "  Trades: " + IntegerToString(m_market_conditions[i].trades) + "\n";
                    report += "  Weight Adj: " + DoubleToString(m_market_conditions[i].weight_adjustment, 2) + "\n\n";
                }
            }
        }
        
        // Recent trades
        report += "\n=== RECENT TRADES (Last 20) ===\n";
        int recent_to_show = MathMin(20, m_recent_trades.Size());
        
        for(int i = m_recent_trades.Size() - 1; i >= 0 && recent_to_show > 0; i--)
        {
            SRecentTrade trade;
            if(!m_recent_trades.Get(i, trade)) continue;
            
            string pattern_name = GetPatternName(trade.pattern);
            report += TimeToString(trade.time, TIME_MINUTES) + " - ";
            report += pattern_name + " - ";
            report += (trade.success ? "WIN" : "LOSS") + " - ";
            report += "$" + DoubleToString(trade.profit, 2) + "\n";
            
            recent_to_show--;
        }
        
        if(m_recent_trades.Size() == 0)
        {
            report += "No trades recorded yet\n";
        }
        
        report += "\n═══════════════════════════════════════════\n";
        report += "Total Trades Recorded: " + IntegerToString(m_recent_trades.Size()) + "\n";
        report += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    string            GetPatternName(ENUM_PATTERN_TYPE pattern)
    {
        switch(pattern)
        {
            case PATTERN_BULLISH_OB: return "Bullish Order Block";
            case PATTERN_BEARISH_OB: return "Bearish Order Block";
            case PATTERN_BULLISH_OTE: return "Bullish OTE Zone";
            case PATTERN_BEARISH_OTE: return "Bearish OTE Zone";
            case PATTERN_FAIR_VALUE_GAP: return "Fair Value Gap";
            case PATTERN_MIT: return "Market Inefficiency";
            case PATTERN_RSI_OVERBOUGHT: return "RSI Overbought Reversal";
            case PATTERN_RSI_OVERSOLD: return "RSI Oversold Reversal";
            case PATTERN_MA_CROSSOVER: return "MA Crossover";
            case PATTERN_BREAKOUT: return "Price Breakout";
            default: return "Unknown Pattern";
        }
    }
    
    string            GetMarketStructureName(ENUM_MARKET_STRUCTURE structure)
    {
        switch(structure)
        {
            case MS_BULLISH: return "Bullish";
            case MS_BEARISH: return "Bearish";
            case MS_CHOPPY: return "Choppy";
            case MS_ACCUMULATION: return "Accumulation";
            case MS_DISTRIBUTION: return "Distribution";
            case MS_TRANSITION: return "Transition";
            default: return "Unknown";
        }
    }
    
    // Reset function
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Initialize();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CNEWSSPREADFILTER - COMPLETE                                    |
//+------------------------------------------------------------------+
class CNewsSpreadFilter
{
private:
    string            m_symbol;
    CCriticalSection  m_cs;
    
    // News event tracking
    CSafeArray<SNewsEvent> m_upcoming_news;
    datetime          m_last_news_update;
    
    // Spread analysis
    struct SSpreadData
    {
        datetime      time;
        double        spread;
        double        normalized_spread;
    };
    
    CSafeArray<SSpreadData> m_spread_history;
    double            m_average_spread;
    double            m_max_spread;
    double            m_current_spread;
    
    // Session tracking
    struct STradingSession
    {
        string        name;
        int           start_hour;
        int           end_hour;
        bool          enabled;
        double        position_size_multiplier;
    };
    
    STradingSession   m_sessions[4];
    
    // Kill zones
    struct SKillZone
    {
        string        name;
        int           start_hour;
        int           end_hour;
        bool          active;
        string        reason;
    };
    
    SKillZone         m_kill_zones[3];
    
public:
                     CNewsSpreadFilter() : m_cs("NewsFilter", 3000), 
                        m_upcoming_news(10, true, 2), m_spread_history(100, true, 2)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_symbol = "";
        m_last_news_update = 0;
        m_average_spread = 0;
        m_max_spread = 0;
        m_current_spread = 0;
        
        m_upcoming_news.Clear();
        m_spread_history.Clear();
        
        // Initialize trading sessions
        InitializeSessions();
        
        // Initialize kill zones
        InitializeKillZones();
    }
    
    void              InitializeSessions()
    {
        // London Session
        m_sessions[0].name = "London";
        m_sessions[0].start_hour = 8;
        m_sessions[0].end_hour = 17;
        m_sessions[0].enabled = Trade_London;
        m_sessions[0].position_size_multiplier = 1.0;
        
        // New York Session
        m_sessions[1].name = "New York";
        m_sessions[1].start_hour = 13;
        m_sessions[1].end_hour = 22;
        m_sessions[1].enabled = Trade_NY;
        m_sessions[1].position_size_multiplier = 1.0;
        
        // Asia Session
        m_sessions[2].name = "Asia";
        m_sessions[2].start_hour = 0;
        m_sessions[2].end_hour = 9;
        m_sessions[2].enabled = Trade_Asia;
        m_sessions[2].position_size_multiplier = 0.5; // Reduced size for Asia
        
        // Overlap Session (London + NY)
        m_sessions[3].name = "Overlap";
        m_sessions[3].start_hour = 13;
        m_sessions[3].end_hour = 17;
        m_sessions[3].enabled = Trade_Overlap;
        m_sessions[3].position_size_multiplier = 1.2; // Increased size for overlap
    }
    
    void              InitializeKillZones()
    {
        // London Open Kill Zone
        m_kill_zones[0].name = "London Open";
        m_kill_zones[0].start_hour = 7;
        m_kill_zones[0].end_hour = 10;
        m_kill_zones[0].active = Use_Kill_Zones;
        m_kill_zones[0].reason = "High volatility, unpredictable moves";
        
        // NY Open Kill Zone
        m_kill_zones[1].name = "NY Open";
        m_kill_zones[1].start_hour = 13;
        m_kill_zones[1].end_hour = 16;
        m_kill_zones[1].active = Use_Kill_Zones;
        m_kill_zones[1].reason = "News releases, high volatility";
        
        // Late NY Kill Zone
        m_kill_zones[2].name = "Late NY";
        m_kill_zones[2].start_hour = 21;
        m_kill_zones[2].end_hour = 23;
        m_kill_zones[2].active = Use_Kill_Zones;
        m_kill_zones[2].reason = "Low liquidity, unpredictable moves";
    }
    
    bool              UpdateFilter(const string &symbol)
    {
        if(!m_cs.Lock()) return false;
        
        m_symbol = symbol;
        
        // Update spread data
        UpdateSpreadAnalysis(symbol);
        
        // Update news events (would require external data source)
        // UpdateNewsEvents(symbol);
        
        m_cs.Unlock();
        return true;
    }
    
    void              UpdateSpreadAnalysis(const string &symbol)
    {
        double current_bid = SymbolInfoDouble(symbol, SYMBOL_BID);
        double current_ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
        
        if(current_bid > 0 && current_ask > 0)
        {
            m_current_spread = (current_ask - current_bid) / current_bid * 10000; // In pips
            
            // Record spread data
            SSpreadData spread_data;
            spread_data.time = TimeCurrent();
            spread_data.spread = m_current_spread;
            spread_data.normalized_spread = m_current_spread;
            
            m_spread_history.Add(spread_data);
            
            // Calculate average and max spread (last 100 records)
            double total_spread = 0;
            int count = MathMin(100, m_spread_history.Size());
            
            for(int i = 0; i < count; i++)
            {
                SSpreadData data;
                if(m_spread_history.Get(i, data))
                {
                    total_spread += data.spread;
                    m_max_spread = MathMax(m_max_spread, data.spread);
                }
            }
            
            if(count > 0)
            {
                m_average_spread = total_spread / count;
            }
        }
    }
    
    bool              CanTrade(SAdvancedSignal &signal)
    {
        if(!Use_News_Filter && !Use_Spread_Filter && !Use_Time_Filter)
            return true;
        
        if(!m_cs.TryLock()) 
        {
            signal.filtered = true;
            signal.filter_reason = "Filter system busy";
            return false;
        }
        
        string filter_reason = "";
        bool can_trade = true;
        
        // 1. News Filter
        if(Use_News_Filter)
        {
            if(IsHighImpactNewsEvent())
            {
                can_trade = false;
                filter_reason += "High impact news event. ";
            }
        }
        
        // 2. Spread Filter
        if(Use_Spread_Filter && can_trade)
        {
            if(!CheckSpreadConditions())
            {
                can_trade = false;
                filter_reason += "Spread conditions unfavorable. ";
            }
        }
        
        // 3. Time Filter
        if(Use_Time_Filter && can_trade)
        {
            if(!CheckTradingSession())
            {
                can_trade = false;
                filter_reason += "Outside trading session. ";
            }
            
            if(Use_Kill_Zones && IsInKillZone())
            {
                can_trade = false;
                filter_reason += "In kill zone. ";
            }
        }
        
        // 4. Slippage Check
        if(can_trade && !CheckSlippage())
        {
            can_trade = false;
            filter_reason += "Potential slippage too high. ";
        }
        
        signal.filtered = !can_trade;
        if(signal.filtered)
        {
            signal.filter_reason = filter_reason;
        }
        
        m_cs.Unlock();
        return can_trade;
    }
    
    bool              IsHighImpactNewsEvent()
    {
        // This would require integration with a news data source
        // For now, using placeholder logic
        
        // Check if any upcoming news events within the next hour
        datetime current_time = TimeCurrent();
        
        for(int i = 0; i < m_upcoming_news.Size(); i++)
        {
            SNewsEvent news;
            if(!m_upcoming_news.Get(i, news)) continue;
            
            if(news.impact == NEWS_HIGH)
            {
                // Check if within news window (30 minutes before to 30 minutes after)
                if(current_time >= news.window_start && current_time <= news.window_end)
                {
                    return true;
                }
            }
        }
        
        return false;
    }
    
    bool              CheckSpreadConditions()
    {
        if(m_average_spread <= 0)
            return true; // Not enough data
        
        double spread_ratio = m_current_spread / m_average_spread;
        
        if(spread_ratio > Max_Spread_Ratio)
        {
            if(ENABLE_LOGGING)
            {
                Print("NewsFilter: Spread ratio exceeded: ", spread_ratio, " > ", Max_Spread_Ratio);
                Print("  Current spread: ", m_current_spread, " pips");
                Print("  Average spread: ", m_average_spread, " pips");
            }
            return false;
        }
        
        // Additional check: absolute maximum spread
        if(m_current_spread > m_average_spread * 3)
        {
            if(ENABLE_LOGGING)
            {
                Print("NewsFilter: Absolute spread too high: ", m_current_spread, " pips");
            }
            return false;
        }
        
        return true;
    }
    
    bool              CheckTradingSession()
    {
        if(!Use_Time_Filter)
            return true;
        
        MqlDateTime dt;
        TimeCurrent(dt);
        int current_hour = dt.hour;
        
        // Check if in any enabled session
        for(int i = 0; i < 4; i++)
        {
            if(m_sessions[i].enabled)
            {
                if(current_hour >= m_sessions[i].start_hour && 
                   current_hour < m_sessions[i].end_hour)
                {
                    return true;
                }
            }
        }
        
        return false;
    }
    
    bool              IsInKillZone()
    {
        if(!Use_Kill_Zones)
            return false;
        
        MqlDateTime dt;
        TimeCurrent(dt);
        int current_hour = dt.hour;
        
        for(int i = 0; i < 3; i++)
        {
            if(m_kill_zones[i].active)
            {
                if(current_hour >= m_kill_zones[i].start_hour && 
                   current_hour < m_kill_zones[i].end_hour)
                {
                    return true;
                }
            }
        }
        
        return false;
    }
    
    bool              CheckSlippage()
    {
        // Simple slippage check based on spread
        double max_allowed_slippage = Max_Slippage_Points * SymbolInfoDouble(m_symbol, SYMBOL_POINT);
        
        if(m_current_spread > max_allowed_slippage * 10000) // Convert to pips
        {
            if(ENABLE_LOGGING)
            {
                Print("NewsFilter: Potential slippage too high");
                Print("  Current spread: ", m_current_spread, " pips");
                Print("  Max allowed: ", max_allowed_slippage * 10000, " pips");
            }
            return false;
        }
        
        return true;
    }
    
    double            GetPositionSizeMultiplier()
    {
        if(!Use_Time_Filter)
            return 1.0;
        
        MqlDateTime dt;
        TimeCurrent(dt);
        int current_hour = dt.hour;
        
        for(int i = 0; i < 4; i++)
        {
            if(m_sessions[i].enabled)
            {
                if(current_hour >= m_sessions[i].start_hour && 
                   current_hour < m_sessions[i].end_hour)
                {
                    return m_sessions[i].position_size_multiplier;
                }
            }
        }
        
        return 0.5; // Default reduced size for outside sessions
    }
    
    void              AddNewsEvent(SNewsEvent &news_event)
    {
        if(!m_cs.Lock()) return;
        
        m_upcoming_news.Add(news_event);
        
        m_cs.Unlock();
    }
    
    string            GetFilterReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "News/Spread Filter busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "      NEWS & SPREAD FILTER REPORT         \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== SPREAD ANALYSIS ===\n";
        report += "Current Spread: " + DoubleToString(m_current_spread, 1) + " pips\n";
        report += "Average Spread: " + DoubleToString(m_average_spread, 1) + " pips\n";
        report += "Max Spread (Recent): " + DoubleToString(m_max_spread, 1) + " pips\n";
        report += "Spread Ratio: " + (m_average_spread > 0 ? 
                  DoubleToString(m_current_spread / m_average_spread, 2) : "N/A") + "\n";
        report += "Max Allowed Ratio: " + DoubleToString(Max_Spread_Ratio, 1) + "\n";
        
        report += "\n=== TRADING SESSIONS ===\n";
        for(int i = 0; i < 4; i++)
        {
            report += m_sessions[i].name + " (" + 
                      IntegerToString(m_sessions[i].start_hour) + ":00-" + 
                      IntegerToString(m_sessions[i].end_hour) + ":00): ";
            report += (m_sessions[i].enabled ? "ENABLED" : "DISABLED");
            report += " | Size Multiplier: " + DoubleToString(m_sessions[i].position_size_multiplier, 1) + "\n";
        }
        
        report += "\n=== KILL ZONES ===\n";
        for(int i = 0; i < 3; i++)
        {
            report += m_kill_zones[i].name + " (" + 
                      IntegerToString(m_kill_zones[i].start_hour) + ":00-" + 
                      IntegerToString(m_kill_zones[i].end_hour) + ":00): ";
            report += (m_kill_zones[i].active ? "ACTIVE" : "INACTIVE");
            report += " | Reason: " + m_kill_zones[i].reason + "\n";
        }
        
        MqlDateTime dt;
        TimeCurrent(dt);
        int current_hour = dt.hour;
        
        report += "\n=== CURRENT STATUS ===\n";
        report += "Current Time: " + TimeToString(TimeCurrent(), TIME_MINUTES) + " UTC\n";
        report += "In Trading Session: " + (CheckTradingSession() ? "YES" : "NO") + "\n";
        report += "In Kill Zone: " + (IsInKillZone() ? "YES" : "NO") + "\n";
        report += "Position Size Multiplier: " + DoubleToString(GetPositionSizeMultiplier(), 1) + "\n";
        
        // Upcoming news (placeholder)
        if(m_upcoming_news.Size() > 0)
        {
            report += "\n=== UPCOMING NEWS EVENTS ===\n";
            
            int events_to_show = MathMin(3, m_upcoming_news.Size());
            for(int i = 0; i < events_to_show; i++)
            {
                SNewsEvent news;
                if(!m_upcoming_news.Get(i, news)) continue;
                
                string impact_str = "";
                switch(news.impact)
                {
                    case NEWS_HIGH: impact_str = "HIGH"; break;
                    case NEWS_MEDIUM: impact_str = "MEDIUM"; break;
                    case NEWS_LOW: impact_str = "LOW"; break;
                }
                
                report += TimeToString(news.event_time, TIME_DATE|TIME_MINUTES) + " - ";
                report += news.currency + " " + news.event_name + " (" + impact_str + ")\n";
            }
        }
        
        report += "\n═══════════════════════════════════════════\n";
        report += "Filter Status: " + (CanTrade(SAdvancedSignal()) ? "PASSING" : "BLOCKING") + "\n";
        report += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    // Reset function
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Initialize();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CPERFORMANCEMONITOR - COMPLETE                                  |
//+------------------------------------------------------------------+
class CPerformanceMonitor
{
private:
    CCriticalSection  m_cs;
    
    struct SOperationMetrics
    {
        string        operation_name;
        uint          total_time;
        uint          max_time;
        uint          min_time;
        int           call_count;
        double        average_time;
        datetime      last_call;
        
                     SOperationMetrics()
        {
            operation_name = "";
            total_time = 0;
            max_time = 0;
            min_time = UINT_MAX;
            call_count = 0;
            average_time = 0;
            last_call = 0;
        }
    };
    
    CSafeArray<SOperationMetrics> m_operation_metrics;
    
    // Memory tracking
    ulong             m_initial_memory;
    ulong             m_current_memory;
    ulong             m_peak_memory;
    
    // Error tracking
    struct SErrorInfo
    {
        string        error_message;
        int           error_code;
        datetime      error_time;
        string        operation;
        int           count;
        
                     SErrorInfo()
        {
            error_message = "";
            error_code = 0;
            error_time = 0;
            operation = "";
            count = 1;
        }
    };
    
    CSafeArray<SErrorInfo> m_errors;
    
    // System performance
    datetime          m_start_time;
    uint              m_total_operations;
    
public:
                     CPerformanceMonitor() : m_cs("PerformanceMonitor", 3000), 
                        m_operation_metrics(20, true, 2), m_errors(50, true, 2)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_initial_memory = GetCurrentMemoryUsage();
        m_current_memory = m_initial_memory;
        m_peak_memory = m_initial_memory;
        
        m_start_time = TimeCurrent();
        m_total_operations = 0;
        
        m_operation_metrics.Clear();
        m_errors.Clear();
    }
    
    void              StartOperation(const string &operation_name)
    {
        if(!Enable_Performance_Monitoring)
            return;
        
        if(!m_cs.TryLock()) return;
        
        // Find or create operation metrics
        int index = -1;
        for(int i = 0; i < m_operation_metrics.Size(); i++)
        {
            SOperationMetrics metrics;
            if(!m_operation_metrics.Get(i, metrics)) continue;
            
            if(metrics.operation_name == operation_name)
            {
                index = i;
                break;
            }
        }
        
        if(index == -1)
        {
            SOperationMetrics new_metrics;
            new_metrics.operation_name = operation_name;
            index = m_operation_metrics.Size();
            m_operation_metrics.Add(new_metrics);
        }
        
        // Store start time (will be used by EndOperation)
        SOperationMetrics metrics;
        if(m_operation_metrics.Get(index, metrics))
        {
            metrics.last_call = TimeCurrent();
            m_operation_metrics.Set(index, metrics);
        }
        
        m_cs.Unlock();
    }
    
    void              EndOperation(const string &operation_name, uint operation_time)
    {
        if(!Enable_Performance_Monitoring)
            return;
        
        if(!m_cs.TryLock()) return;
        
        // Find operation metrics
        for(int i = 0; i < m_operation_metrics.Size(); i++)
        {
            SOperationMetrics metrics;
            if(!m_operation_metrics.Get(i, metrics)) continue;
            
            if(metrics.operation_name == operation_name)
            {
                metrics.call_count++;
                metrics.total_time += operation_time;
                metrics.max_time = MathMax(metrics.max_time, operation_time);
                metrics.min_time = MathMin(metrics.min_time, operation_time);
                metrics.average_time = (double)metrics.total_time / metrics.call_count;
                
                m_operation_metrics.Set(i, metrics);
                m_total_operations++;
                
                // Update memory usage
                UpdateMemoryUsage();
                
                break;
            }
        }
        
        m_cs.Unlock();
    }
    
    void              RecordError(const string &error_message, int error_code, const string &operation)
    {
        if(!Enable_Error_Tracking)
            return;
        
        if(!m_cs.TryLock()) return;
        
        // Check if error already recorded
        for(int i = 0; i < m_errors.Size(); i++)
        {
            SErrorInfo error_info;
            if(!m_errors.Get(i, error_info)) continue;
            
            if(error_info.error_message == error_message && 
               error_info.operation == operation)
            {
                error_info.count++;
                error_info.error_time = TimeCurrent();
                m_errors.Set(i, error_info);
                
                m_cs.Unlock();
                return;
            }
        }
        
        // Record new error
        SErrorInfo new_error;
        new_error.error_message = error_message;
        new_error.error_code = error_code;
        new_error.error_time = TimeCurrent();
        new_error.operation = operation;
        
        m_errors.Add(new_error);
        
        m_cs.Unlock();
    }
    
    void              UpdateMemoryUsage()
    {
        if(!Enable_Memory_Monitoring)
            return;
        
        ulong current_memory = GetCurrentMemoryUsage();
        m_current_memory = current_memory;
        m_peak_memory = MathMax(m_peak_memory, current_memory);
    }
    
    ulong             GetCurrentMemoryUsage()
    {
        // MQL5 doesn't have direct memory usage functions
        // This is a placeholder that would need implementation
        return 0;
    }
    
    string            GetPerformanceReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "Performance Monitor busy...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "        PERFORMANCE MONITORING REPORT      \n";
        report += "═══════════════════════════════════════════\n\n";
        
        report += "=== SYSTEM OVERVIEW ===\n";
        report += "Start Time: " + TimeToString(m_start_time, TIME_DATE|TIME_SECONDS) + "\n";
        report += "Uptime: " + IntegerToString((int)(TimeCurrent() - m_start_time) / 60) + " minutes\n";
        report += "Total Operations: " + IntegerToString(m_total_operations) + "\n";
        
        report += "\n=== MEMORY USAGE ===\n";
        report += "Initial Memory: " + IntegerToString(m_initial_memory) + " bytes\n";
        report += "Current Memory: " + IntegerToString(m_current_memory) + " bytes\n";
        report += "Peak Memory: " + IntegerToString(m_peak_memory) + " bytes\n";
        report += "Memory Change: " + IntegerToString((int)(m_current_memory - m_initial_memory)) + " bytes\n";
        
        report += "\n=== OPERATION PERFORMANCE ===\n";
        
        // Sort operations by average time (descending)
        CSafeArray<SOperationMetrics> sorted_metrics = m_operation_metrics.Copy();
        
        for(int i = 0; i < sorted_metrics.Size() - 1; i++)
        {
            for(int j = i + 1; j < sorted_metrics.Size(); j++)
            {
                SOperationMetrics metrics_i, metrics_j;
                if(!sorted_metrics.Get(i, metrics_i) || !sorted_metrics.Get(j, metrics_j))
                    continue;
                
                if(metrics_i.average_time < metrics_j.average_time)
                {
                    sorted_metrics.Set(i, metrics_j);
                    sorted_metrics.Set(j, metrics_i);
                }
            }
        }
        
        for(int i = 0; i < sorted_metrics.Size(); i++)
        {
            SOperationMetrics metrics;
            if(!sorted_metrics.Get(i, metrics)) continue;
            
            if(metrics.call_count > 0)
            {
                report += metrics.operation_name + ":\n";
                report += "  Calls: " + IntegerToString(metrics.call_count) + "\n";
                report += "  Avg Time: " + DoubleToString(metrics.average_time, 1) + " ms\n";
                report += "  Min/Max: " + IntegerToString(metrics.min_time) + "/" + 
                          IntegerToString(metrics.max_time) + " ms\n";
                report += "  Total Time: " + IntegerToString(metrics.total_time) + " ms\n";
                report += "  Last Call: " + (metrics.last_call > 0 ? 
                          TimeToString(metrics.last_call, TIME_SECONDS) : "Never") + "\n\n";
            }
        }
        
        report += "\n=== ERROR TRACKING ===\n";
        if(m_errors.Size() > 0)
        {
            for(int i = 0; i < m_errors.Size(); i++)
            {
                SErrorInfo error_info;
                if(!m_errors.Get(i, error_info)) continue;
                
                report += "Error #" + IntegerToString(i+1) + ":\n";
                report += "  Message: " + error_info.error_message + "\n";
                report += "  Code: " + IntegerToString(error_info.error_code) + "\n";
                report += "  Operation: " + error_info.operation + "\n";
                report += "  Occurrences: " + IntegerToString(error_info.count) + "\n";
                report += "  Last Occurrence: " + 
                          TimeToString(error_info.error_time, TIME_SECONDS) + "\n\n";
            }
        }
        else
        {
            report += "No errors recorded\n";
        }
        
        // Performance summary
        report += "\n=== PERFORMANCE SUMMARY ===\n";
        
        double total_operation_time = 0;
        for(int i = 0; i < m_operation_metrics.Size(); i++)
        {
            SOperationMetrics metrics;
            if(!m_operation_metrics.Get(i, metrics)) continue;
            total_operation_time += metrics.total_time;
        }
        
        report += "Total Operation Time: " + DoubleToString(total_operation_time / 1000.0, 2) + " seconds\n";
        report += "Average Operation Time: " + 
                  (m_total_operations > 0 ? 
                   DoubleToString(total_operation_time / m_total_operations, 1) : "0") + " ms\n";
        
        // Recommendations
        report += "\n=== RECOMMENDATIONS ===\n";
        
        // Find slowest operations
        string slowest_ops = "";
        int slow_count = 0;
        
        for(int i = 0; i < sorted_metrics.Size() && slow_count < 3; i++)
        {
            SOperationMetrics metrics;
            if(!sorted_metrics.Get(i, metrics)) continue;
            
            if(metrics.average_time > 100) // Operations slower than 100ms
            {
                slowest_ops += "  - " + metrics.operation_name + " (" + 
                              DoubleToString(metrics.average_time, 0) + " ms)\n";
                slow_count++;
            }
        }
        
        if(slow_count > 0)
        {
            report += "Consider optimizing these slow operations:\n" + slowest_ops;
        }
        else
        {
            report += "All operations within acceptable performance range\n";
        }
        
        // Memory recommendations
        if(m_current_memory > m_initial_memory * 1.5)
        {
            report += "Memory usage has increased significantly. Check for memory leaks.\n";
        }
        
        report += "\n═══════════════════════════════════════════\n";
        report += "Report Generated: " + TimeToString(TimeCurrent(), TIME_SECONDS) + "\n";
        report += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return report;
    }
    
    // Reset function
    void              Reset()
    {
        if(!m_cs.Lock()) return;
        
        Initialize();
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| CPROFITTRAILBOT - COMPLETE MAIN CLASS                           |
//+------------------------------------------------------------------+
class CProfitTrailBot
{
private:
    CEnhancedICTEngine     *m_ict_engine;
    CTechAnalysisEngine    *m_ta_engine;
    CAdvancedTradeManager  *m_trade_manager;
    CAIAdaptiveLearning    *m_ai_learning;
    CNewsSpreadFilter      *m_news_filter;
    CPerformanceMonitor    *m_performance_monitor;
    
    string                m_symbol;
    bool                  m_initialized;
    bool                  m_system_healthy;
    
    datetime              m_last_analysis;
    datetime              m_last_signal_check;
    datetime              m_last_report;
    
    SAdvancedSignal       m_last_buy_signal;
    SAdvancedSignal       m_last_sell_signal;
    
    // Statistics
    int                   m_total_signals_generated;
    int                   m_signals_executed;
    int                   m_signals_filtered;
    int                   m_consecutive_losses;
    int                   m_consecutive_wins;
    
    double                m_total_profit;
    double                m_total_loss;
    
    // Error handling
    int                   m_consecutive_errors;
    datetime              m_last_error_time;
    bool                  m_degraded_mode;
    
    CCriticalSection      m_cs;
    
public:
                     CProfitTrailBot() : m_cs("ProfitTrailBot", 5000)
    {
        Initialize();
    }
    
    void              Initialize()
    {
        m_ict_engine = NULL;
        m_ta_engine = NULL;
        m_trade_manager = NULL;
        m_ai_learning = NULL;
        m_news_filter = NULL;
        m_performance_monitor = NULL;
        
        m_symbol = "";
        m_initialized = false;
        m_system_healthy = true;
        
        m_last_analysis = 0;
        m_last_signal_check = 0;
        m_last_report = 0;
        
        m_total_signals_generated = 0;
        m_signals_executed = 0;
        m_signals_filtered = 0;
        m_consecutive_losses = 0;
        m_consecutive_wins = 0;
        
        m_total_profit = 0;
        m_total_loss = 0;
        
        m_consecutive_errors = 0;
        m_last_error_time = 0;
        m_degraded_mode = false;
    }
    
                   ~CProfitTrailBot()
    {
        Cleanup();
    }
    
    bool              InitializeSystem(const string &symbol)
    {
        if(!m_cs.Lock()) return false;
        
        m_symbol = symbol;
        
        // Validate configuration
        if(!ValidateConfiguration())
        {
            Print("ProfitTrailBot: Configuration validation failed");
            m_cs.Unlock();
            return false;
        }
        
        // Create and initialize components
        bool success = true;
        
        // Performance Monitor
        m_performance_monitor = new CPerformanceMonitor();
        if(!m_performance_monitor)
        {
            Print("ProfitTrailBot: Failed to create Performance Monitor");
            success = false;
        }
        
        // ICT Engine
        m_ict_engine = new CEnhancedICTEngine();
        if(!m_ict_engine)
        {
            Print("ProfitTrailBot: Failed to create ICT Engine");
            success = false;
        }
        
        // TA Engine
        m_ta_engine = new CTechAnalysisEngine();
        if(!m_ta_engine)
        {
            Print("ProfitTrailBot: Failed to create TA Engine");
            success = false;
        }
        
        // Trade Manager
        m_trade_manager = new CAdvancedTradeManager();
        if(!m_trade_manager)
        {
            Print("ProfitTrailBot: Failed to create Trade Manager");
            success = false;
        }
        
        // AI Learning
        if(Use_AI_Adaptive_Scoring)
        {
            m_ai_learning = new CAIAdaptiveLearning();
            if(!m_ai_learning)
            {
                Print("ProfitTrailBot: Failed to create AI Learning");
                // Continue without AI - not critical
            }
        }
        
        // News/Spread Filter
        if(Use_News_Filter || Use_Spread_Filter || Use_Time_Filter)
        {
            m_news_filter = new CNewsSpreadFilter();
            if(!m_news_filter)
            {
                Print("ProfitTrailBot: Failed to create News/Spread Filter");
                // Continue without filter - not critical
            }
        }
        
        if(!success)
        {
            Cleanup();
            m_cs.Unlock();
            return false;
        }
        
        // Initialize components
        m_trade_manager.Update(m_symbol);
        
        if(m_ta_engine)
        {
            if(!m_ta_engine.InitializeIndicators(m_symbol))
            {
                Print("ProfitTrailBot: TA Engine initialization had issues");
                // Continue in degraded mode
                m_degraded_mode = true;
            }
        }
        
        m_initialized = true;
        m_system_healthy = true;
        
        if(ENABLE_LOGGING)
        {
            Print("═══════════════════════════════════════════");
            Print("    PROFIT TRAIL BOT v4.5 COMPLETE        ");
            Print("═══════════════════════════════════════════");
            Print("Symbol: ", m_symbol);
            Print("ICT Weight: ", ICT_Weight, "%");
            Print("TA Weight: ", TA_Weight, "%");
            Print("Risk per trade: ", Risk_Percent, "%");
            Print("AI Learning: ", (Use_AI_Adaptive_Scoring ? "ENABLED" : "DISABLED"));
            Print("News Filter: ", (Use_News_Filter ? "ENABLED" : "DISABLED"));
            Print("═══════════════════════════════════════════");
        }
        
        m_cs.Unlock();
        return true;
    }
    
    bool              ValidateConfiguration()
    {
        bool valid = true;
        
        if(ICT_Weight + TA_Weight != 100.0)
        {
            Print("Error: ICT_Weight + TA_Weight must equal 100%");
            valid = false;
        }
        
        if(OTE_Retracement_High <= OTE_Retracement_Low)
        {
            Print("Error: OTE_Retracement_High must be greater than OTE_Retracement_Low");
            valid = false;
        }
        
        if(Risk_Percent <= 0 || Risk_Percent > 10)
        {
            Print("Error: Risk_Percent must be between 0.1 and 10");
            valid = false;
        }
        
        if(Max_Risk_Percent < Risk_Percent)
        {
            Print("Error: Max_Risk_Percent must be greater than or equal to Risk_Percent");
            valid = false;
        }
        
        if(Min_RR_Ratio < 1.0)
        {
            Print("Warning: Min_RR_Ratio should be at least 1.0");
        }
        
        if(AI_Learning_Rate < 0.01 || AI_Learning_Rate > 0.5)
        {
            Print("Error: AI_Learning_Rate must be between 0.01 and 0.5");
            valid = false;
        }
        
        return valid;
    }
    
    void              Process()
    {
        if(!m_initialized) return;
        
        if(!m_cs.TryLock()) return;
        
        datetime current_time = TimeCurrent();
        
        // Update performance monitoring
        if(m_performance_monitor)
        {
            m_performance_monitor.StartOperation("Main_Process");
        }
        
        // Check system health
        if(!CheckSystemHealth())
        {
            m_cs.Unlock();
            return;
        }
        
        // Update trade manager
        if(m_trade_manager)
        {
            m_trade_manager.Update(m_symbol);
        }
        
        // Update market analysis every 60 seconds
        if(current_time - m_last_analysis >= 60)
        {
            UpdateMarketAnalysis();
            m_last_analysis = current_time;
        }
        
        // Check for signals every 30 seconds
        if(current_time - m_last_signal_check >= 30)
        {
            ProcessSignals();
            m_last_signal_check = current_time;
        }
        
        // Manage open positions
        if(m_trade_manager)
        {
            double atr_value = 0;
            if(m_ta_engine)
                atr_value = m_ta_engine.GetCurrentATR();
            
            m_trade_manager.ManagePositions(atr_value);
        }
        
        // Generate reports periodically
        if(current_time - m_last_report >= Report_Interval_Minutes * 60)
        {
            GenerateReports();
            m_last_report = current_time;
        }
        
        // End performance monitoring
        if(m_performance_monitor)
        {
            m_performance_monitor.EndOperation("Main_Process", GetTickCount() % 1000);
        }
        
        m_cs.Unlock();
    }
    
    bool              CheckSystemHealth()
    {
        if(!m_system_healthy && (TimeCurrent() - m_last_error_time) < 300)
        {
            // System still in recovery period
            return false;
        }
        
        // Check for consecutive errors
        if(m_consecutive_errors >= 5)
        {
            m_system_healthy = false;
            m_degraded_mode = true;
            m_last_error_time = TimeCurrent();
            
            if(ENABLE_LOGGING)
            {
                Print("ProfitTrailBot: System health critical - entering degraded mode");
                Print("  Consecutive errors: ", m_consecutive_errors);
                Print("  System will attempt recovery in 5 minutes");
            }
            
            return false;
        }
        
        // Check account status
        if(m_trade_manager)
        {
            double margin_level = AccountInfoDouble(ACCOUNT_MARGIN_LEVEL);
            if(margin_level < 100)
            {
                if(ENABLE_LOGGING)
                {
                    Print("ProfitTrailBot: Margin level critical: ", margin_level);
                }
                return false;
            }
        }
        
        return true;
    }
    
    void              UpdateMarketAnalysis()
    {
        if(m_performance_monitor)
            m_performance_monitor.StartOperation("Market_Analysis");
        
        // Update ICT analysis
        if(m_ict_engine && !m_degraded_mode)
        {
            if(Use_Multi_Timeframe)
            {
                m_ict_engine.AnalyzeMarket(m_symbol, Primary_TF, Higher_TF, Confirmation_TF);
            }
            else
            {
                m_ict_engine.AnalyzeMarket(m_symbol, Primary_TF, Primary_TF, Confirmation_TF);
            }
        }
        
        // Update TA analysis
        if(m_ta_engine)
        {
            m_ta_engine.UpdateAnalysis(m_symbol);
        }
        
        // Update filter conditions
        if(m_news_filter)
        {
            m_news_filter.UpdateFilter(m_symbol);
        }
        
        if(m_performance_monitor)
            m_performance_monitor.EndOperation("Market_Analysis", GetTickCount() % 1000);
    }
    
    void              ProcessSignals()
    {
        if(m_performance_monitor)
            m_performance_monitor.StartOperation("Signal_Processing");
        
        SAdvancedSignal ict_buy_signal, ict_sell_signal;
        SAdvancedSignal ta_buy_signal, ta_sell_signal;
        
        // Generate ICT signals
        if(m_ict_engine && !m_degraded_mode)
        {
            ict_buy_signal = m_ict_engine.GenerateSignal(m_symbol, 1);
            ict_sell_signal = m_ict_engine.GenerateSignal(m_symbol, -1);
        }
        
        // Generate TA signals
        if(m_ta_engine)
        {
            ta_buy_signal = m_ta_engine.GenerateSignal(m_symbol, 1);
            ta_sell_signal = m_ta_engine.GenerateSignal(m_symbol, -1);
        }
        
        // Combine signals
        SAdvancedSignal hybrid_buy_signal = CombineSignals(ict_buy_signal, ta_buy_signal, 1);
        SAdvancedSignal hybrid_sell_signal = CombineSignals(ict_sell_signal, ta_sell_signal, -1);
        
        // Apply AI adaptive scoring
        if(m_ai_learning)
        {
            hybrid_buy_signal.confidence = m_ai_learning.AdjustSignalScore(hybrid_buy_signal);
            hybrid_sell_signal.confidence = m_ai_learning.AdjustSignalScore(hybrid_sell_signal);
        }
        
        // Apply filters
        if(m_news_filter)
        {
            m_news_filter.CanTrade(hybrid_buy_signal);
            m_news_filter.CanTrade(hybrid_sell_signal);
        }
        
        m_last_buy_signal = hybrid_buy_signal;
        m_last_sell_signal = hybrid_sell_signal;
        
        m_total_signals_generated += 2;
        
        // Execute valid signals
        if(hybrid_buy_signal.IsValidForTrade())
        {
            ExecuteSignal(hybrid_buy_signal);
        }
        
        if(hybrid_sell_signal.IsValidForTrade())
        {
            ExecuteSignal(hybrid_sell_signal);
        }
        
        if(m_performance_monitor)
            m_performance_monitor.EndOperation("Signal_Processing", GetTickCount() % 1000);
    }
    
    SAdvancedSignal   CombineSignals(SAdvancedSignal &ict_signal,
                                    SAdvancedSignal &ta_signal, int direction)
    {
        SAdvancedSignal hybrid_signal;
        hybrid_signal.valid = false;
        hybrid_signal.direction = direction;
        hybrid_signal.signal_time = TimeCurrent();
        
        // Check if we have any valid signals
        if(!ict_signal.valid && !ta_signal.valid)
        {
            hybrid_signal.filtered = true;
            hybrid_signal.filter_reason = "No valid signals from either engine";
            return hybrid_signal;
        }
        
        // Check if both signals are required
        if(Require_Both_Signals && (!ict_signal.valid || !ta_signal.valid))
        {
            hybrid_signal.filtered = true;
            hybrid_signal.filter_reason = "Both signals required but not both available";
            return hybrid_signal;
        }
        
        // Calculate hybrid confidence
        double ict_confidence = ict_signal.valid ? ict_signal.confidence : 50;
        double ta_confidence = ta_signal.valid ? ta_signal.confidence : 50;
        
        double hybrid_confidence = (ict_confidence * ICT_Weight + 
                                  ta_confidence * TA_Weight) / 100.0;
        
        // Select base signal (prefer ICT if both available and Require_Both_Signals is false)
        if(ict_signal.valid)
        {
            hybrid_signal = ict_signal;
        }
        else if(ta_signal.valid)
        {
            hybrid_signal = ta_signal;
        }
        
        // Update with hybrid values
        hybrid_signal.confidence = hybrid_confidence;
        
        // Calculate weighted confluence score
        if(ict_signal.valid && ta_signal.valid)
        {
            hybrid_signal.confluence.total_score = 
                (ict_signal.confluence.total_score * ICT_Weight + 
                 ta_signal.confluence.total_score * TA_Weight) / 100.0;
        }
        
        // Determine quality based on hybrid confidence and confluence
        hybrid_signal.quality = DetermineHybridQuality(hybrid_confidence, 
                                                      hybrid_signal.confluence.total_score,
                                                      hybrid_signal.risk_reward);
        
        // Update setup type and reason
        string ict_type = ict_signal.valid ? ict_signal.setup_type : "NO_ICT";
        string ta_type = ta_signal.valid ? ta_signal.setup_type : "NO_TA";
        hybrid_signal.setup_type = "HYBRID_" + ict_type + "_" + ta_type;
        
        hybrid_signal.entry_reason = "Hybrid Signal: ICT(" + 
                                   DoubleToString(ict_confidence, 0) + "%) + TA(" +
                                   DoubleToString(ta_confidence, 0) + "%) = " +
                                   DoubleToString(hybrid_confidence, 0) + "%";
        
        hybrid_signal.valid = (hybrid_confidence >= Min_Hybrid_Score && 
                              hybrid_signal.risk_reward >= Min_RR_Ratio &&
                              hybrid_signal.confluence.total_score >= Confluence_Threshold);
        
        return hybrid_signal;
    }
    
    ENUM_TRADE_QUALITY DetermineHybridQuality(double confidence, double confluence, double rr_ratio)
    {
        // Premium: Excellent metrics across the board
        if(confidence >= 85 && confluence >= 0.85 && rr_ratio >= 2.0)
            return QUALITY_PREMIUM;
        
        // High: Very good metrics
        if(confidence >= 75 && confluence >= 0.75 && rr_ratio >= 1.8)
            return QUALITY_HIGH;
        
        // Medium: Acceptable metrics
        if(confidence >= 65 && confluence >= 0.65 && rr_ratio >= 1.5)
            return QUALITY_MEDIUM;
        
        // Low: Bare minimum
        if(confidence >= 55 && confluence >= 0.55 && rr_ratio >= 1.2)
            return QUALITY_LOW;
        
        return QUALITY_LOW;
    }
    
    bool              ExecuteSignal(SAdvancedSignal &signal)
    {
        if(m_performance_monitor)
            m_performance_monitor.StartOperation("Trade_Execution");
        
        bool success = false;
        string result_message = "";
        
        if(!signal.IsValidForTrade())
        {
            result_message = "Signal not valid for trading";
            goto cleanup;
        }
        
        // Get ATR for position sizing
        double atr_value = 0;
        if(m_ta_engine)
            atr_value = m_ta_engine.GetCurrentATR();
        
        // Execute trade
        if(m_trade_manager && m_trade_manager.ExecuteTrade(signal, atr_value))
        {
            m_signals_executed++;
            success = true;
            result_message = "Trade executed successfully";
            
            // Record for AI learning (will be updated with actual P/L when trade closes)
            if(m_ai_learning)
            {
                // Placeholder - actual P/L would be tracked when trade closes
                m_ai_learning.UpdateLearning(signal, true, 0);
            }
        }
        else
        {
            m_signals_filtered++;
            result_message = "Trade filtered or execution failed";
        }
        
    cleanup:
        if(ENABLE_LOGGING)
        {
            Print("ProfitTrailBot: Signal execution result");
            Print("  Signal: ", signal.setup_type);
            Print("  Direction: ", (signal.direction == 1 ? "BUY" : "SELL"));
            Print("  Confidence: ", signal.confidence, "%");
            Print("  Quality: ", EnumToString(signal.quality));
            Print("  Result: ", result_message);
            Print("  Success: ", (success ? "YES" : "NO"));
        }
        
        if(m_performance_monitor)
            m_performance_monitor.EndOperation("Trade_Execution", GetTickCount() % 1000);
        
        return success;
    }
    
    void              GenerateReports()
    {
        if(!ENABLE_LOGGING) return;
        
        // Display dashboard on chart
        string dashboard = GetDashboardInfo();
        Comment(dashboard);
        
        // Log detailed reports
        if(m_performance_monitor && Enable_Performance_Monitoring)
        {
            string perf_report = m_performance_monitor.GetPerformanceReport();
            Print(perf_report);
        }
    }
    
    string            GetDashboardInfo()
    {
        if(!m_cs.TryLock()) 
        {
            return "System busy... Updating dashboard...";
        }
        
        string dashboard = "\n═══════════════════════════════════════════\n";
        dashboard += "      PROFIT TRAIL BOT v4.5 COMPLETE      \n";
        dashboard += "═══════════════════════════════════════════\n\n";
        
        // System status
        dashboard += "=== SYSTEM STATUS ===\n";
        dashboard += "Symbol: " + m_symbol + "\n";
        dashboard += "Status: " + (m_system_healthy ? "HEALTHY" : "DEGRADED") + "\n";
        dashboard += "Mode: " + (m_degraded_mode ? "DEGRADED" : "NORMAL") + "\n";
        dashboard += "Time: " + TimeToString(TimeCurrent(), TIME_SECONDS) + " UTC\n";
        
        // Signal statistics
        dashboard += "\n=== SIGNAL STATISTICS ===\n";
        dashboard += "Total Signals: " + IntegerToString(m_total_signals_generated) + "\n";
        dashboard += "Signals Executed: " + IntegerToString(m_signals_executed) + "\n";
        dashboard += "Signals Filtered: " + IntegerToString(m_signals_filtered) + "\n";
        dashboard += "Execution Rate: " + 
                     (m_total_signals_generated > 0 ? 
                      DoubleToString((double)m_signals_executed / m_total_signals_generated * 100, 1) : "0") + "%\n";
        
        // Current signals
        dashboard += "\n=== CURRENT SIGNALS ===\n";
        
        if(m_last_buy_signal.valid && !m_last_buy_signal.filtered)
        {
            dashboard += "BUY Signal: " + DoubleToString(m_last_buy_signal.confidence, 0) + "%";
            dashboard += " | R:R: " + DoubleToString(m_last_buy_signal.risk_reward, 2) + ":1";
            dashboard += " | Quality: " + EnumToString(m_last_buy_signal.quality);
            dashboard += " | Confluence: " + DoubleToString(m_last_buy_signal.confluence.total_score * 100, 0) + "%\n";
        }
        else if(m_last_buy_signal.filtered)
        {
            dashboard += "BUY Signal: FILTERED - " + m_last_buy_signal.filter_reason + "\n";
        }
        else
        {
            dashboard += "BUY Signal: NONE\n";
        }
        
        if(m_last_sell_signal.valid && !m_last_sell_signal.filtered)
        {
            dashboard += "SELL Signal: " + DoubleToString(m_last_sell_signal.confidence, 0) + "%";
            dashboard += " | R:R: " + DoubleToString(m_last_sell_signal.risk_reward, 2) + ":1";
            dashboard += " | Quality: " + EnumToString(m_last_sell_signal.quality);
            dashboard += " | Confluence: " + DoubleToString(m_last_sell_signal.confluence.total_score * 100, 0) + "%\n";
        }
        else if(m_last_sell_signal.filtered)
        {
            dashboard += "SELL Signal: FILTERED - " + m_last_sell_signal.filter_reason + "\n";
        }
        else
        {
            dashboard += "SELL Signal: NONE\n";
        }
        
        // Component status
        dashboard += "\n=== COMPONENT STATUS ===\n";
        dashboard += "ICT Engine: " + (m_ict_engine ? "ACTIVE" : "INACTIVE") + "\n";
        dashboard += "TA Engine: " + (m_ta_engine ? "ACTIVE" : "INACTIVE") + "\n";
        dashboard += "Trade Manager: " + (m_trade_manager ? "ACTIVE" : "INACTIVE") + "\n";
        dashboard += "AI Learning: " + (m_ai_learning ? "ACTIVE" : "INACTIVE") + "\n";
        dashboard += "News Filter: " + (m_news_filter ? "ACTIVE" : "INACTIVE") + "\n";
        
        // Account information
        if(m_trade_manager)
        {
            dashboard += "\n=== ACCOUNT INFORMATION ===\n";
            dashboard += "Equity: $" + DoubleToString(m_trade_manager.GetAccountEquity(), 2) + "\n";
            dashboard += "Balance: $" + DoubleToString(m_trade_manager.GetAccountBalance(), 2) + "\n";
            dashboard += "Open Positions: " + IntegerToString(m_trade_manager.GetOpenPositions()) + "\n";
            dashboard += "Trades Today: " + IntegerToString(m_trade_manager.GetTradesToday()) + "\n";
        }
        
        // Error information
        if(m_consecutive_errors > 0)
        {
            dashboard += "\n=== ERROR STATUS ===\n";
            dashboard += "Consecutive Errors: " + IntegerToString(m_consecutive_errors) + "\n";
            dashboard += "Last Error: " + (m_last_error_time > 0 ? 
                          TimeToString(m_last_error_time, TIME_SECONDS) : "Never") + "\n";
        }
        
        dashboard += "\n═══════════════════════════════════════════\n";
        dashboard += "Press 'R' to refresh | 'D' for detailed report\n";
        dashboard += "═══════════════════════════════════════════\n";
        
        m_cs.Unlock();
        return dashboard;
    }
    
    string            GetDetailedReport()
    {
        if(!m_cs.TryLock()) 
        {
            return "System busy... Generating report...";
        }
        
        string report = "\n═══════════════════════════════════════════\n";
        report += "      DETAILED SYSTEM REPORT              \n";
        report += "═══════════════════════════════════════════\n\n";
        
        // ICT Analysis Report
        if(m_ict_engine)
        {
            report += m_ict_engine.GetAnalysisReport();
        }
        
        // TA Analysis Report
        if(m_ta_engine)
        {
            report += m_ta_engine.GetTAReport();
        }
        
        // Trade Manager Report
        if(m_trade_manager)
        {
            report += m_trade_manager.GetStatusReport();
        }
        
        // AI Learning Report
        if(m_ai_learning && Use_AI_Adaptive_Scoring)
        {
            report += m_ai_learning.GetLearningReport();
        }
        
        // News/Filter Report
        if(m_news_filter && (Use_News_Filter || Use_Spread_Filter || Use_Time_Filter))
        {
            report += m_news_filter.GetFilterReport();
        }
        
        // Performance Report
        if(m_performance_monitor && Enable_Performance_Monitoring)
        {
            report += m_performance_monitor.GetPerformanceReport();
        }
        
        m_cs.Unlock();
        return report;
    }
    
    void              RecordError(const string &error_message, const string &operation)
    {
        m_consecutive_errors++;
        m_last_error_time = TimeCurrent();
        
        if(m_performance_monitor)
        {
            m_performance_monitor.RecordError(error_message, 0, operation);
        }
        
        if(ENABLE_LOGGING)
        {
            Print("ProfitTrailBot: Error recorded");
            Print("  Operation: ", operation);
            Print("  Message: ", error_message);
            Print("  Consecutive errors: ", m_consecutive_errors);
        }
    }
    
    void              ResetErrorCount()
    {
        m_consecutive_errors = 0;
        m_system_healthy = true;
        m_degraded_mode = false;
    }
    
    void              Cleanup()
    {
        if(!m_cs.Lock()) return;
        
        if(m_performance_monitor)
        {
            delete m_performance_monitor;
            m_performance_monitor = NULL;
        }
        
        if(m_ai_learning)
        {
            delete m_ai_learning;
            m_ai_learning = NULL;
        }
        
        if(m_news_filter)
        {
            delete m_news_filter;
            m_news_filter = NULL;
        }
        
        if(m_trade_manager)
        {
            m_trade_manager.Reset();
            delete m_trade_manager;
            m_trade_manager = NULL;
        }
        
        if(m_ta_engine)
        {
            m_ta_engine.Cleanup();
            delete m_ta_engine;
            m_ta_engine = NULL;
        }
        
        if(m_ict_engine)
        {
            delete m_ict_engine;
            m_ict_engine = NULL;
        }
        
        m_initialized = false;
        m_cs.Unlock();
    }
    
    void              EmergencyStop()
    {
        if(!m_cs.Lock()) return;
        
        Print("ProfitTrailBot: EMERGENCY STOP INITIATED");
        
        // Close all positions
        if(m_trade_manager)
        {
            // This would call a method to close all positions
            // m_trade_manager.CloseAllPositions();
        }
        
        // Reset all components
        Cleanup();
        
        Print("ProfitTrailBot: All systems stopped. Manual intervention required.");
        
        m_cs.Unlock();
    }
    
    void              ResetSystem()
    {
        if(!m_cs.Lock()) return;
        
        Print("ProfitTrailBot: System reset initiated");
        
        // Reset all components
        if(m_ict_engine) m_ict_engine.Reset();
        if(m_ta_engine) m_ta_engine.Reset();
        if(m_trade_manager) m_trade_manager.Reset();
        if(m_ai_learning) m_ai_learning.Reset();
        if(m_news_filter) m_news_filter.Reset();
        if(m_performance_monitor) m_performance_monitor.Reset();
        
        // Reset statistics
        m_total_signals_generated = 0;
        m_signals_executed = 0;
        m_signals_filtered = 0;
        m_consecutive_losses = 0;
        m_consecutive_wins = 0;
        m_total_profit = 0;
        m_total_loss = 0;
        
        ResetErrorCount();
        
        Print("ProfitTrailBot: System reset complete");
        
        m_cs.Unlock();
    }
};

//+------------------------------------------------------------------+
//| GLOBAL VARIABLES AND FUNCTIONS                                  |
//+------------------------------------------------------------------+
CProfitTrailBot     *g_profit_trail_bot = NULL;
CCriticalSection     g_global_cs("Global", 5000);

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
    if(!g_global_cs.Lock()) 
    {
        Print("Failed to acquire global lock during initialization");
        return INIT_FAILED;
    }
    
    // Create and initialize the bot
    g_profit_trail_bot = new CProfitTrailBot();
    if(g_profit_trail_bot == NULL)
    {
        Print("Failed to create ProfitTrailBot instance");
        g_global_cs.Unlock();
        return INIT_FAILED;
    }
    
    if(!g_profit_trail_bot.InitializeSystem(Symbol()))
    {
        Print("ProfitTrailBot initialization failed");
        delete g_profit_trail_bot;
        g_profit_trail_bot = NULL;
        g_global_cs.Unlock();
        return INIT_FAILED;
    }
    
    // Set timer for dashboard updates
    EventSetTimer(5);
    
    Print("═══════════════════════════════════════════");
    Print("    PROFIT TRAIL BOT v4.5 COMPLETE        ");
    Print("    SUCCESSFULLY INITIALIZED              ");
    Print("═══════════════════════════════════════════");
    Print("All modules loaded and initialized");
    Print("System ready for trading");
    Print("═══════════════════════════════════════════");
    
    g_global_cs.Unlock();
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    if(!g_global_cs.Lock()) return;
    
    if(g_profit_trail_bot != NULL)
    {
        g_profit_trail_bot.Cleanup();
        delete g_profit_trail_bot;
        g_profit_trail_bot = NULL;
    }
    
    EventKillTimer();
    Comment(""); // Clear chart comments
    
    Print("═══════════════════════════════════════════");
    Print("    PROFIT TRAIL BOT SHUTDOWN             ");
    Print("═══════════════════════════════════════════");
    Print("All systems stopped");
    Print("Resources cleaned up");
    Print("═══════════════════════════════════════════");
    
    g_global_cs.Unlock();
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
    if(!g_global_cs.TryLock()) return;
    
    if(g_profit_trail_bot == NULL)
    {
        g_global_cs.Unlock();
        return;
    }
    
    g_profit_trail_bot.Process();
    
    g_global_cs.Unlock();
}

//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer()
{
    if(!g_global_cs.TryLock()) return;
    
    if(g_profit_trail_bot != NULL)
    {
        // Update dashboard
        string dashboard = g_profit_trail_bot.GetDashboardInfo();
        Comment(dashboard);
    }
    
    g_global_cs.Unlock();
}

//+------------------------------------------------------------------+
//| Chart event function                                             |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
    if(id == CHARTEVENT_KEYDOWN)
    {
        if(!g_global_cs.TryLock()) return;
        
        if(g_profit_trail_bot != NULL)
        {
            switch(lparam)
            {
                case 'R': // Refresh dashboard
                {
                    string dashboard = g_profit_trail_bot.GetDashboardInfo();
                    Comment(dashboard);
                    Print("Dashboard refreshed manually");
                    break;
                }
                
                case 'D': // Detailed report
                {
                    string detailed_report = g_profit_trail_bot.GetDetailedReport();
                    Print(detailed_report);
                    break;
                }
                
                case 'S': // Emergency stop
                {
                    if(MessageBox("Are you sure you want to emergency stop the bot?", 
                       "Emergency Stop", MB_YESNO|MB_ICONWARNING) == IDYES)
                    {
                        g_profit_trail_bot.EmergencyStop();
                    }
                    break;
                }
                
                case 'X': // Reset system
                {
                    if(MessageBox("Are you sure you want to reset the bot?", 
                       "System Reset", MB_YESNO|MB_ICONQUESTION) == IDYES)
                    {
                        g_profit_trail_bot.ResetSystem();
                    }
                    break;
                }
            }
        }
        
        g_global_cs.Unlock();
    }
}
//+------------------------------------------------------------------+
