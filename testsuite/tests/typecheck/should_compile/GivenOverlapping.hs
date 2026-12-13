{-# OPTIONS_GHC -Wno-redundant-constraints -Wno-simplifiable-class-constraints #-}
{-# LANGUAGE FunctionalDependencies #-} module Main where

import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (undefined, maybe, error)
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

