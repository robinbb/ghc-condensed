{-# LANGUAGE CPP, MagicHash, UnboxedTuples #-}
{-# OPTIONS_GHC -fobject-code #-}

module Obj where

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
