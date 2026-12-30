{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE UndecidableInstances #-}
-- Some options to make this module faster to compile
{-# OPTIONS_GHC -O0 -fmax-pmcheck-models=1 #-}
{-# OPTIONS_GHC -Wno-orphans #-}

module C.Expr.Posix64 (
  module C.Operator.Classes,
  module C.Expr.Posix64,
) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import C.Operator.Classes
import C.Operator.GenInstances (cExprInstances)
import C.Type (OS (..), Platform (..), WordWidth (..))

--------------------------------------------------------------------------------

$( cExprInstances
     ( Platform
         { platformWordWidth = WordWidth64
         , platformOS = Posix
         }
     )
 )
