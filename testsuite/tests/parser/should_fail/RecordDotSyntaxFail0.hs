{-# LANGUAGE OverloadedRecordDot #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
no = Foo { bar.baz = 1 }
  -- Syntax error: Can't use '.' in construction.
