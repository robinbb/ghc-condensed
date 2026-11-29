{-# LANGUAGE OverloadedRecordDot #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
data Foo = Foo { foo :: Int }

main = do
  let a = Foo { foo = 1 }
  print $ (const "hello") a .foo
      -- Syntax error: f r .x is illegal.
