-- !!! Infix decls w/ infix data constructors

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

infix 6 |-

ps  |-  q:qs   = undefined
