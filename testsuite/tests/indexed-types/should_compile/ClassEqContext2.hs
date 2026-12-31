
module ClassEqContext  where 

import Prelude

class (Show a,a ~ b) => C a b
