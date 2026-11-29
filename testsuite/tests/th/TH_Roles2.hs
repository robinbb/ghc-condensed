{-# LANGUAGE TemplateHaskell, RoleAnnotations #-}

module TH_Roles2 where

import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return))

import Language.Haskell.TH

$( return [ DataD [] (mkName "T") [KindedTV (mkName "a") BndrReq (VarT (mkName "k"))]
            Nothing [] []
          , RoleAnnotD (mkName "T") [RepresentationalR] ] )

