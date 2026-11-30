{-# LANGUAGE CPP, MagicHash, UnboxedTuples #-}
{-# OPTIONS_GHC -fbyte-code #-}

module ByteCode where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Function (($))
import Data.String (String)
import Text.Show (Show(show))

import GHC.Exts
import GHC.Word
import GHC.Int
import Types

#include "Common.hs-incl"
