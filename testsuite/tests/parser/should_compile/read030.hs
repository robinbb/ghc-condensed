-- !!! Infix decls w/ infix data constructors

-- GHC used to barf on this...

module ShouldCompile where

import Prelude (undefined)
import Prelude (error)

infix 2 |-, |+

_  |-  _:_   = undefined
_ |- _ = error "|-: unexpected arguments"
_  |+  _:_:_ = undefined
_ |+ _ = error "|+: unexpected arguments"
