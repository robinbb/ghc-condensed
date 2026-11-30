{-# LANGUAGE CPP, UnboxedTuples, MagicHash #-}
{-# OPTIONS_GHC -fobject-code #-}

#include "MachDeps.h"

module Obj where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List ((++))
import Data.Either (Either(Left, Right))
import Data.Bool (otherwise)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Integer, even)

import GHC.Exts
import GHC.Word

#include "Common.hs-incl"
