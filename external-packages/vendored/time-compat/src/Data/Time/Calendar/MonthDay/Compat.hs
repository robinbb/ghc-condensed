{-# LANGUAGE CPP #-}
module Data.Time.Calendar.MonthDay.Compat (
    MonthOfYear, DayOfMonth, DayOfYear,
    data January,
    data February,
    data March,
    data April,
    data May,
    data June,
    data July,
    data August,
    data September,
    data October,
    data November,
    data December,
    monthAndDayToDayOfYear,
    monthAndDayToDayOfYearValid,
    dayOfYearToMonthAndDay,
    monthLength,
) where

import Data.Time.Orphans ()

import Data.Time.Calendar.MonthDay


