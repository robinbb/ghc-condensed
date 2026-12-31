{-# OPTIONS_GHC -Wno-redundant-constraints #-}
{-# LANGUAGE FunctionalDependencies #-} module Main where

import Prelude
import qualified Data.List.NonEmpty as NE
class C a where

class D a where
 dop :: a -> a

instance C a => D [a] where
 dop = undefined

class J a b | a -> b
 where j :: a -> b -> ()

instance J Bool Int where
 j = undefined

foo :: D [Int] => ()
-- Weird test case: (D [Int]) is simplifiable
foo = j True (maybe (error "head: empty list") NE.head (NE.nonEmpty (dop [undefined])))

main = return ()

