
-- Test that we deal gracefully with non-fields in updates

import Prelude  -- prelude-imports: no dump; list the names by hand
data S = MkS { x :: Int }
data T = MkT { x :: Int }

y :: Bool
y = True

-- y isn't a field
f r = r { x = 3, y = False }

main = return ()
