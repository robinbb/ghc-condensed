{-# LANGUAGE UndecidableSuperClasses #-}

module T11480 where

import Prelude

class C [a] => D a
class D a => C a

foo :: C a => a -> a
foo = undefined
