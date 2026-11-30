{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module ClosedFam1 where

import Control.Monad ((>>), (>>=))

import Data.Maybe (Maybe)
import Data.Bool (Bool)
import Data.Char (Char)
import Control.Monad (Monad(return))
import Data.Int (Int)

import Language.Haskell.TH

$(do { decl <- [d| type family Foo a (b :: k) where
                     Foo Int Bool = Int
                     Foo a Maybe = Bool
                     Foo b (x :: Bool) = Char |]
     ; reportWarning (pprint decl)
     ; return [] })

