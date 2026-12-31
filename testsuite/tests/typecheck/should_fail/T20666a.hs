{-# LANGUAGE UndecidableInstances #-}

module T20666a where

import Prelude

type family F a

class Eq (F a) => D a
class Eq (F a) => C a

instance D [a] => C [a]

