{-# LANGUAGE TemplateHaskell #-}

module ClosedFam1 where

import Prelude

import Language.Haskell.TH

$(do { decl <- [d| type family Foo a (b :: k) where
                     Foo Int Bool = Int
                     Foo _ Maybe = Bool
                     Foo _ (_ :: Bool) = Char |]
     ; reportWarning (pprint decl)
     ; return [] })

