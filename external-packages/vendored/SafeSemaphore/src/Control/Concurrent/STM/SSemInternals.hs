{-# LANGUAGE CPP, StandaloneDeriving #-}

-----------------------------------------------------------------------------
-- |
-- Module      :  Control.Concurrent.STM.SSemInternals
-- Copyright   :  (c) Chris Kuklewicz, 2012
-- License     :  BSD-style
-- 
-- Maintainer  :  haskell@list.mightyreason.com
-- Stability   :  experimental
-- Portability :  non-portable (concurrency)
--
-- Very simple quantity semaphore. Declared here so that private constructor
-- can be shared in both STM and IO APIs but hidden from user.
--
-----------------------------------------------------------------------------

module Control.Concurrent.STM.SSemInternals(SSem(SSem)) where

import Prelude

import Control.Concurrent.STM.TVar(TVar)


newtype SSem = SSem (TVar Int)
             deriving ( Eq
                      )

