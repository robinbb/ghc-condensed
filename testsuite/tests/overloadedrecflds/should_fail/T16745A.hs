module T16745A where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T16745B        (field)  -- imports both 'field's
import T16745D hiding (foo)    -- allowed, hides both 'foo' fields

foo = foo

wrong = field -- ambiguous which 'field' is meant
