import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';
import { ScrollArea } from '@/components/ui/scroll-area';
import {
  Home,
  Users,
  Calendar,
  DollarSign,
  UserCheck,
  Shield,
  Car,
  Camera,
  CreditCard,
  Building2,
  UserCog,
  LogOut
} from 'lucide-react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { getCurrentUser, hasPermission } from '@/lib/auth';
import { useAuth } from '@/contexts/AuthContext';

const navigation: Array<{
  name: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
  permission: string;
  adminOnly?: boolean;
}> = [
    { name: 'Dashboard', href: '/dashboard', icon: Home, permission: 'dashboard' },
    { name: 'Residents', href: '/residents', icon: Users, permission: 'residents' },
    { name: 'Maintenance Payments', href: '/maintenance-payments', icon: CreditCard, permission: 'maintenance_payments' },
    // Commented out - to be implemented later
    // { name: 'Amenities', href: '/amenities', icon: Calendar, permission: 'amenities' },
    // { name: 'Finance', href: '/finance', icon: DollarSign, permission: 'finance' },
    // { name: 'Visitors', href: '/visitors', icon: UserCheck, permission: 'visitors' },
    // { name: 'Security', href: '/security', icon: Shield, permission: 'security' },
    // { name: 'Advanced Security', href: '/security-advanced', icon: Camera, permission: 'security' },
    // { name: 'Parking', href: '/parking', icon: Car, permission: 'parking' },
    { name: 'Vendors', href: '/vendors', icon: Building2, permission: 'vendors' },
    { name: 'Users', href: '/users', icon: UserCog, permission: 'users', adminOnly: true },
  ];

interface SidebarProps {
  isCollapsed?: boolean;
}

export function Sidebar({ isCollapsed = false }: SidebarProps) {
  const location = useLocation();
  const navigate = useNavigate();
  const currentUser = getCurrentUser();
  const { logout } = useAuth();

  const filteredNavigation = navigation.filter(item => {
    // Check if item is admin-only
    if (item.adminOnly && currentUser.role !== 'admin') {
      return false;
    }
    return hasPermission(item.permission, 'read');
  });

  return (
    <div
      className={cn(
        'flex h-full flex-col bg-white border-r border-black/10 flex-shrink-0 transition-all duration-200',
        isCollapsed ? 'w-16' : 'w-64'
      )}
    >
      <div className={cn('flex h-16 items-center justify-center border-b border-black/10 px-6', isCollapsed && 'px-3')}>
        {isCollapsed ? (
          <img
            src="/images/logosmall.png"
            alt="SCASA Logo"
            className="h-10 w-10 object-contain"
          />
        ) : (
          <img
            src="/images/SASTA (1).png"
            alt="SCASA"
            className="h-12 w-auto object-contain"
          />
        )}
      </div>
      <ScrollArea className="flex-1">
        <nav className={cn('flex flex-col gap-2 p-4', isCollapsed && 'p-2')}>
          {filteredNavigation.map((item) => {
            const isActive = location.pathname === item.href;
            return (
              <Link key={item.name} to={item.href}>
                <Button
                  variant="ghost"
                  className={cn(
                    'relative w-full justify-start overflow-hidden rounded-lg border border-transparent transition-all duration-150 group',
                    isCollapsed ? 'px-3 py-2' : 'px-4 py-3',
                    isActive
                      ? 'bg-[#8c52ff] text-white shadow-sm hover:bg-[#8c52ff] hover:text-white'
                      : 'text-black hover:bg-[#8c52ff]/10 hover:text-black'
                  )}
                >
                  <span
                    className={cn(
                      'absolute inset-y-2 left-1 w-1 rounded-full transition-opacity',
                      isActive ? 'opacity-100 bg-white' : 'opacity-0 group-hover:opacity-70 bg-[#8c52ff]'
                    )}
                  />
                  <item.icon
                    className={cn(
                      'h-4 w-4 transition-colors',
                      !isCollapsed && 'mr-2',
                      isActive ? 'text-white' : 'text-black/70 group-hover:text-black'
                    )}
                  />
                  <span
                    className={cn(
                      'truncate text-left text-sm font-medium',
                      isCollapsed && 'hidden'
                    )}
                  >
                    {item.name}
                  </span>
                </Button>
              </Link>
            );
          })}
        </nav>
      </ScrollArea>

      <div className={cn('border-t border-black/10 p-4', isCollapsed && 'p-3')}>
        <Button
          variant="outline"
          className={cn(
            'w-full justify-start border-black/20 text-black hover:bg-[#8c52ff] hover:text-white hover:border-[#8c52ff] transition-all duration-150',
            isCollapsed ? 'px-3' : 'px-4'
          )}
          onClick={() => {
            logout();
            navigate('/login');
          }}
        >
          <LogOut className={cn('h-4 w-4', !isCollapsed && 'mr-2')} />
          {!isCollapsed && <span>Logout</span>}
        </Button>
      </div>
    </div>
  );
}