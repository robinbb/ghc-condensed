{-# LANGUAGE GHC2021 #-}
module T13644 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T13644A

baseENDECfuncs :: FuncId -> ()
baseENDECfuncs FuncId{ name = nm } = undefined
