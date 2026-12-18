{-# LANGUAGE CPP #-}
{-# LANGUAGE Safe #-}
{-# LANGUAGE MagicHash #-}
-- This module deliberately declares orphan instances:
{-# OPTIONS_GHC -Wno-orphans #-}

-- |
--
-- Module      :  Text.Show.Functions
-- Copyright   :  (c) The University of Glasgow 2001
-- License     :  BSD-style (see the file libraries/base/LICENSE)
--
-- Maintainer  :  libraries@haskell.org
-- Stability   :  provisional
-- Portability :  portable
--
-- Optional instance of 'Text.Show.Show' for functions:
--
-- > instance Show (a -> b) where
-- >    showsPrec _ _ = showString "<function>"
--

module Text.Show.Functions () where

import Prelude
import qualified GHC.Internal.Types as Rebindable (unpackCString#, unpackCStringUtf8#)

-- | @since 2.01
instance Show (a -> b) where
        showsPrec _ _ = showString "<function>"
