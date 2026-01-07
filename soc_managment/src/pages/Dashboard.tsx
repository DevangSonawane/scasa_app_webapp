import { useState, useEffect, useRef } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { getCurrentUser } from '@/lib/auth';
import { supabase } from '@/lib/supabase';
import {
  Users,
  Wrench,
  DollarSign,
  Loader2,
  Building2,
  CreditCard,
  FileText,
  Settings,
  CheckCircle2
} from 'lucide-react';
import { toast } from 'sonner';
import { cn } from '@/lib/utils';

export default function Dashboard() {
  const currentUser = getCurrentUser();
  const [isLoading, setIsLoading] = useState(true);
  const [dashboardStats, setDashboardStats] = useState({
    pendingMaintenance: 0,
    pendingBills: 0,
    totalVendors: 0
  });

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      setIsLoading(true);

      // Fetch pending maintenance requests
      const { count: maintenanceCount } = await supabase
        .from('maintenance_requests')
        .select('*', { count: 'exact', head: true })
        .eq('status', 'pending');

      // Fetch pending maintenance payments
      const { data: paymentsData } = await supabase
        .from('maintenance_payments')
        .select('status, due_date')
        .in('status', ['unpaid', 'overdue', 'partial']);

      const pendingBills = paymentsData?.filter(p => p.status === 'unpaid' || p.status === 'partial').length || 0;

      // Fetch total vendors
      const { count: vendorsCount } = await supabase
        .from('vendors')
        .select('*', { count: 'exact', head: true });

      setDashboardStats({
        pendingMaintenance: maintenanceCount || 0,
        pendingBills: pendingBills,
        totalVendors: vendorsCount || 0
      });
    } catch (error) {
      console.error('Error fetching dashboard data:', error);
      toast.error('Failed to load dashboard data');
    } finally {
      setIsLoading(false);
    }
  };

  // Simple count-up animation when value changes
  function CountUpNumber({ value, className }: { value: number; className?: string }) {
    const [displayValue, setDisplayValue] = useState(0);
    const prevValue = useRef(value);

    useEffect(() => {
      const start = prevValue.current;
      const end = value;
      const duration = 600; // ms
      const startTime = performance.now();

      const step = (now: number) => {
        const progress = Math.min((now - startTime) / duration, 1);
        const eased = 1 - Math.pow(1 - progress, 3); // ease-out
        const current = Math.round(start + (end - start) * eased);
        setDisplayValue(current);
        if (progress < 1) requestAnimationFrame(step);
      };

      requestAnimationFrame(step);
      prevValue.current = end;
    }, [value]);

    return <span className={className}>{displayValue}</span>;
  }

  return (
    <DashboardLayout>
      <div className="space-y-6">
        <div>
          <h1 className="text-3xl font-bold tracking-tight text-black">
            Welcome back, {currentUser.name}!
          </h1>
          <p className="text-black/70">
            Here's what's happening in your society today.
          </p>
        </div>

        {/* Introduction and Features */}
        <Card className="border-black/10 shadow-sm bg-white">
          <CardContent className="pt-6">
            <div className="space-y-6">
              <div>
                <h2 className="text-2xl font-bold text-black mb-2">
                  SCASA
                </h2>
                <p className="text-black/70 leading-relaxed">
                  SCASA is a comprehensive digital solution designed to streamline and modernize the management of housing societies.
                  Our platform empowers administrators, receptionists, and residents with powerful tools to manage daily operations,
                  track finances, handle maintenance, and maintain transparent communication.
                </p>
              </div>

              <div>
                <h3 className="text-lg font-semibold text-black mb-4">Key Features</h3>
                <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <Users className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Resident Management</h4>
                      <p className="text-sm text-black/70">Comprehensive resident database with flat details and contact information</p>
                    </div>
                  </div>

                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <CreditCard className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Maintenance Payments</h4>
                      <p className="text-sm text-black/70">Automated billing, payment tracking, and receipt generation</p>
                    </div>
                  </div>

                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <Wrench className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Maintenance Requests</h4>
                      <p className="text-sm text-black/70">Track and manage maintenance requests with status updates</p>
                    </div>
                  </div>

                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <Building2 className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Vendor Management</h4>
                      <p className="text-sm text-black/70">Manage vendors, invoices, and track payment history</p>
                    </div>
                  </div>

                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <FileText className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Invoice & Receipts</h4>
                      <p className="text-sm text-black/70">Generate professional invoices and receipts in PDF format</p>
                    </div>
                  </div>

                  <div className="flex items-start space-x-3 p-3 rounded-lg bg-white border border-black/10 hover:bg-[#8c52ff]/10 hover:border-[#8c52ff]/30 transition-colors">
                    <div className="p-2 rounded-lg bg-[#8c52ff]/10 text-[#8c52ff]">
                      <Settings className="h-5 w-5" />
                    </div>
                    <div>
                      <h4 className="font-semibold text-black">Role-Based Access</h4>
                      <p className="text-sm text-black/70">Secure access control with admin, receptionist, and resident roles</p>
                    </div>
                  </div>
                </div>
              </div>

              <div className="pt-4 border-t border-black/10">
                <div className="flex items-center space-x-2 text-sm text-black/70">
                  <CheckCircle2 className="h-4 w-4 text-[#8c52ff]" />
                  <span>Real-time data synchronization</span>
                  <span className="text-black/30">•</span>
                  <CheckCircle2 className="h-4 w-4 text-[#8c52ff]" />
                  <span>Secure cloud-based storage</span>
                  <span className="text-black/30">•</span>
                  <CheckCircle2 className="h-4 w-4 text-[#8c52ff]" />
                  <span>Mobile-responsive design</span>
                </div>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Dashboard Statistics */}
        {isLoading ? (
          <div className="flex items-center justify-center py-12">
            <Loader2 className="h-8 w-8 animate-spin text-[#8c52ff]" />
          </div>
        ) : (
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            {[
              {
                title: 'Resident Pending Maintenance',
                value: dashboardStats.pendingMaintenance,
                subtitle: 'Requires attention',
                color: 'text-black',
                iconColor: 'text-[#8c52ff]',
                icon: Wrench,
                bgColor: 'bg-[#8c52ff]',
              },
              {
                title: 'Pending Bills',
                value: dashboardStats.pendingBills,
                subtitle: 'Unpaid bills',
                color: 'text-black',
                iconColor: 'text-[#8c52ff]',
                icon: DollarSign,
                bgColor: 'bg-[#8c52ff]',
              },
              {
                title: 'Total Vendor',
                value: dashboardStats.totalVendors,
                subtitle: 'Registered vendors',
                color: 'text-black',
                iconColor: 'text-[#8c52ff]',
                icon: Building2,
                bgColor: 'bg-[#8c52ff]',
              },
            ].map((card, idx) => {
              const Icon = card.icon;
              return (
                <Card
                  key={card.title}
                  className="relative overflow-hidden border border-black/10 shadow-sm bg-white transition-all duration-200 hover:-translate-y-1 hover:shadow-lg hover:border-[#8c52ff]/30"
                >
                  <div className={cn('absolute left-0 top-0 h-full w-1', card.bgColor)} />
                  <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                    <CardTitle className="text-sm font-semibold text-black">{card.title}</CardTitle>
                    <Icon className={cn('h-4 w-4', card.iconColor)} />
                  </CardHeader>
                  <CardContent className="space-y-1">
                    <div className={cn('text-3xl font-bold tracking-tight', card.color)}>
                      <CountUpNumber value={card.value} />
                    </div>
                    <p className="text-xs text-black/70">{card.subtitle}</p>
                  </CardContent>
                </Card>
              );
            })}
          </div>
        )}
      </div>
    </DashboardLayout>
  );
}