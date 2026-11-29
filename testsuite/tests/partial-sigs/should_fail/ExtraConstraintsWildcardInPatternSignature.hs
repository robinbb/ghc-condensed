module ExtraConstraintsWildcardInPatternSignature where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo (x :: _ => _) y = x == y
