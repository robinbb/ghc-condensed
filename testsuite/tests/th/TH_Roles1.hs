{-# LANGUAGE TemplateHaskell, GHC2021 #-}

module TH_Roles1 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$( return [ DataD [] (mkName "T") [PlainTV (mkName "a") BndrReq] Nothing [] []
          , RoleAnnotD (mkName "T") [RepresentationalR] ] )

