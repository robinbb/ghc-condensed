{-# LANGUAGE BangPatterns               #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings          #-}

module Heist.Compiled.LowLevel
  (
  -- * Lower level promise functions
    Promise
  , newEmptyPromise
  , getPromise
  , putPromise
  , adjustPromise

  ) where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Heist.Compiled.Internal
