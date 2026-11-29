{-# OPTIONS_GHC -Wno-redundant-constraints -Wno-simplifiable-class-constraints #-}
{-# OPTIONS_GHC -Wno-x-partial #-}
{-# LANGUAGE FunctionalDependencies #-}

import Data.List (head)
import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Prelude (undefined)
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
foo = j True (head (dop [undefined]))

main = return ()

