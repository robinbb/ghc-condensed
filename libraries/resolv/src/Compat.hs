{-# LANGUAGE CPP #-}

-- |
-- Copyright: © 2017 Herbert Valerio Riedel
-- SPDX-License-Identifier: GPL-2.0-or-later
module Compat
    ( toStrict
    , fromStrict
    , guard
    , replicateM
    , unless
    , when
    , A.Applicative(..)
    , (<$>)
    , Mon.Monoid(..)
    , Foldable
    , F.forM_
    , toList
    , traverse
    , T.Traversable
    , module Data.Word
    , module Data.Int
    , module Data.Maybe
    , putInt32be
    , getInt32be
    ) where

--import qualified Data.ByteString.Lazy as BSL

import           Control.Applicative  as A
import           Control.Monad        as M
import           Data.Binary.Get
import           Data.Binary.Put
import           Data.ByteString.Lazy (fromStrict, toStrict)
import           Data.Foldable        as F
import           Data.Int
import           Data.Maybe
import           Data.Monoid          as Mon (Monoid (..))
import           Data.Traversable     as T
import           Data.Word


