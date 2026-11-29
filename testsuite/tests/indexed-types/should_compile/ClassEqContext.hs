{-# LANGUAGE TypeFamilies #-}

module ClassEqContext  where 

import Prelude (type (~))

class a ~ b => C a b
