module TH_spliceDecl3_Lib
where

import Prelude

import Language.Haskell.TH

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
