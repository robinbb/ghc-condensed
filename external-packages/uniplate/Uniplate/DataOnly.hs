{-# LANGUAGE CPP #-}
{-# OPTIONS_GHC -Wno-simplifiable-class-constraints #-}
module Uniplate.DataOnly where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Generics.Uniplate.DataOnly
import Data.Generics.Uniplate.Data.Instances
#define SKIP_ZIPPER
#include "CommonInc.hs"
