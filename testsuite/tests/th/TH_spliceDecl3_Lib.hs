module TH_spliceDecl3_Lib
where

import Data.List (map, (++))
import Control.Monad (Monad(return))

import Language.Haskell.TH
import Prelude (error)

rename' :: Dec -> Q [Dec]
rename' (DataD ctxt tyName tyvars ksig cons derivs) =
  return [DataD ctxt (stripMod tyName) tyvars ksig
          (map renameCons cons) derivs]
  where
    renameCons (NormalC conName tys) = NormalC (stripMod conName) tys
    renameCons _ = error "renameCons: unexpected argument"
    --
    stripMod v = mkName (nameBase v ++ "'")
rename' _ = error "rename': unexpected argument"
