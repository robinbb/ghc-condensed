-- Regression test for #495

import Prelude (lookup)

-- inlining an undeclared identifier should give error, not panic...
{-# INLINE blarg #-}

-- even if the identifier is imported in the Prelude...
{-# INLINE lookup #-}
