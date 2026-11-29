
import Prelude  -- prelude-imports: no dump; list the names by hand
class A a where
 op1 :: a

class B a where
 op2 :: b -> b

class A a where
 op3 :: a
