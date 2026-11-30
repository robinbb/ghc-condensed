{-# LANGUAGE CPP #-}
{-# OPTIONS_GHC -fobject-code #-}

module Obj where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Bool (Bool(True))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import Prelude (Num((+)))

import Types

#include "Common.hs-incl"
