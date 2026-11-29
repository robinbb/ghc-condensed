{-# LANGUAGE OverloadedRecordDot #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
no Foo { bar.baz = x } = undefined
  -- Syntax error: Field selector syntax doesn't participate
  -- in patterns
