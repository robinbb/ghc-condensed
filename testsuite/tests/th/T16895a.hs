{-# LANGUAGE TemplateHaskell #-}

module T16895a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

main = print $(uInfixE [|1|] [|id id|] [|2|])
