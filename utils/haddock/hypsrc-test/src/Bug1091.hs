{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE CPP #-}
module Bug1091 where

import GHC.Records (getField)

import Prelude

#include "Include1For1091.h"
