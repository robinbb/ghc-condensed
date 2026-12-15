{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
module AssocDefaultNotAssoc where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

type family F a

$(do
  clsDecl <- classD (return []) (mkName "Cls") [plainTV (mkName "_")] []
                  [ tySynInstD (tySynEqn Nothing (appT (conT ''F) (varT (mkName "_a"))) (conT ''Int)) ]
  return [clsDecl])
