{-# LANGUAGE OverloadedStrings #-}

module IfaceSharingName where

import Data.String (fromString)
import Prelude (fromInteger)
import Prelude (error)

import Data.List (map)

import Lib ()
import GHC.Builtin.Uniques
import GHC.Builtin.Modules
import GHC.Types.Name
import GHC.Types.SrcLoc

(f1, f2, f3, f4, f5) = case map mkVarOcc ["a", "b","c","d","e"] of { [f1',f2',f3',f4',f5'] -> (f1', f2', f3', f4', f5'); _ -> error "f1: unexpected value" }

(u1, u2, u3, u4, u5) = case map mkPreludeMiscIdUnique [10000..10004] of { [u1',u2',u3',u4',u5'] -> (u1', u2', u3', u4', u5'); _ -> error "u1: unexpected value" }

m = gHC_PRIM

names = [ mkExternalName u1 m f1 noSrcSpan
        , mkExternalName u2 m f2 noSrcSpan
        , mkExternalName u3 m f3 noSrcSpan
        , mkExternalName u4 m f4 noSrcSpan
        , mkExternalName u5 m f5 noSrcSpan ]
