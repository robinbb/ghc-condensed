-- !!! Infix decls w/ infix data constructors

-- GHC used to barf on this...

module ShouldCompile where

import Prelude (undefined)
import Prelude (error)

infix 2 |-, |+

ps  |-  q:qs   = undefined
_ |- _ = error "|-: unexpected arguments"
ps  |+  p:q:qs = undefined
_ |+ _ = error "|+: unexpected arguments"
