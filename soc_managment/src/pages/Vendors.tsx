import { useState, useEffect, useRef } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent, AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle, AlertDialogTrigger } from '@/components/ui/alert-dialog';
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Label } from '@/components/ui/label';
import {
  Search,
  Plus,
  Trash2,
  Building2,
  Phone,
  Mail,
  DollarSign,
  Loader2,
  CheckCircle,
  Eye,
  FileText
} from 'lucide-react';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { useNavigate } from 'react-router-dom';
import { supabase } from '@/lib/supabase';
import { toast } from 'sonner';
import { getCurrentUser, isAdminOrReceptionist } from '@/lib/auth';
import { cn } from '@/lib/utils';

interface Vendor {
  id: string;
  vendor_name: string;
  email: string;
  phone_number: string;
  work_details: string | null;
  total_bill: number;
  outstanding_bill: number;
  paid_bill: number;
  created_at: string;
}

export default function Vendors() {
  const navigate = useNavigate();
  const currentUser = getCurrentUser();
  const [vendors, setVendors] = useState<Vendor[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [deleteVendorId, setDeleteVendorId] = useState<string | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [isPaying, setIsPaying] = useState(false);
  const [showPaymentDialog, setShowPaymentDialog] = useState(false);
  const [selectedVendor, setSelectedVendor] = useState<Vendor | null>(null);
  const [amountPaid, setAmountPaid] = useState('');

  useEffect(() => {
    fetchVendors();
  }, []);

  const fetchVendors = async () => {
    try {
      setIsLoading(true);
      const { data, error } = await supabase
        .from('vendors')
        .select('*')
        .order('created_at', { ascending: false });

      if (error) throw error;
      setVendors(data || []);
    } catch (error: any) {
      console.error('Error fetching vendors:', error);
      toast.error('Failed to fetch vendors');
    } finally {
      setIsLoading(false);
    }
  };

  const handleDelete = async (vendorId: string) => {
    try {
      setIsDeleting(true);
      const { error } = await supabase
        .from('vendors')
        .delete()
        .eq('id', vendorId);

      if (error) throw error;

      toast.success('Vendor deleted successfully');
      fetchVendors();
      setDeleteVendorId(null);
    } catch (error: any) {
      console.error('Error deleting vendor:', error);
      toast.error('Failed to delete vendor');
    } finally {
      setIsDeleting(false);
    }
  };

  const handleOpenPaymentDialog = (vendor: Vendor) => {
    setSelectedVendor(vendor);
    setAmountPaid(vendor.outstanding_bill.toString());
    setShowPaymentDialog(true);
  };

  const handleSubmitPayment = async () => {
    if (!selectedVendor) return;

    const paidAmount = parseFloat(amountPaid);
    const outstandingAmount = Number(selectedVendor.outstanding_bill);

    if (isNaN(paidAmount) || paidAmount <= 0) {
      toast.error('Please enter a valid amount');
      return;
    }

    if (paidAmount > outstandingAmount) {
      toast.error('Amount paid cannot exceed outstanding amount');
      return;
    }

    setIsPaying(true);
    try {
      // Calculate new amounts
      const newPaidBill = Number(selectedVendor.paid_bill) + paidAmount;
      const newOutstandingBill = outstandingAmount - paidAmount;

      // Update vendor bills
      const { error: updateError } = await supabase
        .from('vendors')
        .update({
          paid_bill: newPaidBill,
          outstanding_bill: newOutstandingBill,
        })
        .eq('id', selectedVendor.id);

      if (updateError) throw updateError;

      // Save to billing_history
      const { error: historyError } = await supabase
        .from('billing_history')
        .insert({
          vendor_id: selectedVendor.id,
          amount_paid: paidAmount,
          payment_date: new Date().toISOString().split('T')[0],
        });

      if (historyError) throw historyError;

      toast.success(`Payment of ₹${paidAmount.toLocaleString('en-IN', { maximumFractionDigits: 2 })} recorded successfully`);
      setShowPaymentDialog(false);
      setSelectedVendor(null);
      setAmountPaid('');
      fetchVendors();
    } catch (error: any) {
      console.error('Error processing payment:', error);
      toast.error('Failed to process payment');
    } finally {
      setIsPaying(false);
    }
  };

  const filteredVendors = vendors.filter(vendor => {
    const query = searchTerm.toLowerCase();
    return (
      vendor.vendor_name.toLowerCase().includes(query) ||
      vendor.email.toLowerCase().includes(query) ||
      vendor.phone_number.includes(query) ||
      (vendor.work_details && vendor.work_details.toLowerCase().includes(query))
    );
  });

  const stats = {
    total: vendors.length,
    totalBill: vendors.reduce((sum, v) => sum + Number(v.total_bill), 0),
    outstandingBill: vendors.reduce((sum, v) => sum + Number(v.outstanding_bill), 0),
    paidBill: vendors.reduce((sum, v) => sum + Number(v.paid_bill), 0),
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
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold tracking-tight">Vendor Management</h1>
            <p className="text-muted-foreground">
              Manage vendors, invoices, and track payments
            </p>
          </div>
          {isAdminOrReceptionist() && (
          <div className="flex space-x-2">
              <Button variant="outline" onClick={() => navigate('/vendors/create-invoice')}>
                <FileText className="mr-2 h-4 w-4" />
                Create Invoice
              </Button>
            <Button onClick={() => navigate('/vendors/create')}>
              <Plus className="mr-2 h-4 w-4" />
              Add Vendor
            </Button>
          </div>
          )}
        </div>

        {/* Statistics Cards */}
        <div className="grid gap-4 md:grid-cols-4">
          {[
            {
              title: 'Total Vendors',
              value: stats.total,
              subtitle: 'Registered vendors',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
              icon: Building2,
              bgColor: 'bg-[#8c52ff]',
              isCurrency: false,
            },
            {
              title: 'Total Bill',
              value: stats.totalBill,
              subtitle: 'All time',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
              icon: DollarSign,
              bgColor: 'bg-[#8c52ff]',
              isCurrency: true,
            },
            {
              title: 'Outstanding Bill',
              value: stats.outstandingBill,
              subtitle: 'Pending payment',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
              icon: DollarSign,
              bgColor: 'bg-[#8c52ff]',
              isCurrency: true,
            },
            {
              title: 'Paid Bill',
              value: stats.paidBill,
              subtitle: 'Total paid',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
              icon: DollarSign,
              bgColor: 'bg-[#8c52ff]',
              isCurrency: true,
            },
          ].map((card) => {
            const Icon = card.icon;
            return (
              <Card
                key={card.title}
                className="relative overflow-hidden border border-black/10 shadow-sm transition-all duration-200 hover:-translate-y-1 hover:shadow-lg hover:border-[#8c52ff]/30"
              >
                <div className={cn('absolute left-0 top-0 h-full w-1', card.bgColor)} />
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                  <CardTitle className="text-sm font-semibold text-black">{card.title}</CardTitle>
                  <Icon className={cn('h-4 w-4', card.iconColor)} />
            </CardHeader>
                <CardContent className="space-y-1">
                  <div className={cn('text-2xl font-bold tracking-tight', card.color)}>
                    {card.isCurrency ? (
                      <>₹<CountUpNumber value={Math.round(card.value)} /></>
                    ) : (
                      <CountUpNumber value={card.value} />
                    )}
                  </div>
                  <p className="text-xs text-muted-foreground">{card.subtitle}</p>
            </CardContent>
          </Card>
            );
          })}
        </div>

        {/* Search */}
        <Card>
          <CardContent className="pt-6">
            <div className="relative">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                placeholder="Search vendors by name, email, phone, or work details..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>
          </CardContent>
        </Card>

        {/* Vendors Table */}
        <Card>
          <CardContent className="p-0">
            {isLoading ? (
              <div className="flex items-center justify-center py-8">
                <Loader2 className="h-8 w-8 animate-spin text-primary" />
              </div>
            ) : filteredVendors.length === 0 ? (
              <div className="text-center py-12">
                <Building2 className="mx-auto h-12 w-12 text-muted-foreground" />
                <h3 className="mt-2 text-sm font-semibold text-foreground">No vendors found</h3>
                <p className="mt-1 text-sm text-muted-foreground">
                  {searchTerm ? 'Try adjusting your search terms.' : 'Get started by adding a new vendor.'}
                </p>
                {!searchTerm && isAdminOrReceptionist() && (
                  <Button onClick={() => navigate('/vendors/create')} className="mt-4">
                    <Plus className="mr-2 h-4 w-4" />
                    Add Vendor
                  </Button>
                )}
              </div>
            ) : (
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Vendor Name</TableHead>
                    <TableHead>Email</TableHead>
                    <TableHead>Phone Number</TableHead>
                    <TableHead>Work Details</TableHead>
                    <TableHead>Total Bill</TableHead>
                    <TableHead>Outstanding Bill</TableHead>
                    <TableHead>Paid Bill</TableHead>
                    <TableHead className="text-right">Actions</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {filteredVendors.map((vendor) => (
                    <TableRow key={vendor.id}>
                      <TableCell className="font-medium">{vendor.vendor_name}</TableCell>
                      <TableCell>
                        <div className="flex items-center">
                          <Mail className="h-3 w-3 mr-1 text-muted-foreground" />
                          {vendor.email}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="flex items-center">
                          <Phone className="h-3 w-3 mr-1 text-muted-foreground" />
                          {vendor.phone_number}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="max-w-xs truncate" title={vendor.work_details || ''}>
                          {vendor.work_details || '-'}
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="font-medium">
                          ₹<CountUpNumber value={Math.round(Number(vendor.total_bill))} />
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="font-medium text-orange-600">
                          ₹<CountUpNumber value={Math.round(Number(vendor.outstanding_bill))} />
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="font-medium text-green-600">
                          ₹<CountUpNumber value={Math.round(Number(vendor.paid_bill))} />
                        </div>
                      </TableCell>
                      <TableCell className="text-right">
                        <div className="flex items-center justify-end space-x-2">
                          <Button
                            variant="outline"
                            size="sm"
                            onClick={() => navigate(`/vendors/${vendor.id}`)}
                            title="View Vendor"
                          >
                            <Eye className="h-4 w-4" />
                          </Button>
                          {isAdminOrReceptionist() && (
                            <>
                          {Number(vendor.outstanding_bill) > 0 && (
                            <Button
                              variant="default"
                              size="sm"
                              onClick={() => handleOpenPaymentDialog(vendor)}
                              disabled={isPaying}
                                  className="bg-gradient-to-r from-emerald-500 to-emerald-600 hover:from-emerald-600 hover:to-emerald-700 text-white shadow-md hover:shadow-lg transition-all duration-200 font-semibold"
                              title="Mark as Paid"
                            >
                              <CheckCircle className="mr-2 h-4 w-4" />
                              Paid
                            </Button>
                          )}
                          <AlertDialog>
                            <AlertDialogTrigger asChild>
                              <Button
                                variant="outline"
                                size="sm"
                                onClick={() => setDeleteVendorId(vendor.id)}
                                disabled={isDeleting}
                                title="Delete Vendor"
                              >
                                <Trash2 className="h-4 w-4 text-destructive" />
                              </Button>
                            </AlertDialogTrigger>
                            <AlertDialogContent>
                              <AlertDialogHeader>
                                <AlertDialogTitle>Are you sure?</AlertDialogTitle>
                                <AlertDialogDescription>
                                  This action cannot be undone. This will permanently delete the vendor
                                  <strong> {vendor.vendor_name}</strong> and all associated invoices.
                                </AlertDialogDescription>
                              </AlertDialogHeader>
                              <AlertDialogFooter>
                                <AlertDialogCancel onClick={() => setDeleteVendorId(null)}>
                                  Cancel
                                </AlertDialogCancel>
                                <AlertDialogAction
                                  onClick={() => handleDelete(vendor.id)}
                                  className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
                                >
                                  {isDeleting ? (
                                    <>
                                      <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                                      Deleting...
                                    </>
                                  ) : (
                                    'Delete'
                                  )}
                                </AlertDialogAction>
                              </AlertDialogFooter>
                            </AlertDialogContent>
                          </AlertDialog>
                            </>
                          )}
                        </div>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>

        {/* Payment Dialog */}
        <Dialog open={showPaymentDialog} onOpenChange={setShowPaymentDialog}>
          <DialogContent className="sm:max-w-[500px]">
            <DialogHeader>
              <DialogTitle>Record Payment</DialogTitle>
              <DialogDescription>
                Enter the payment details for the vendor
              </DialogDescription>
            </DialogHeader>
            {selectedVendor && (
              <div className="space-y-4 py-4">
                <div className="grid gap-4">
                  <div className="space-y-2">
                    <Label className="text-sm font-medium text-muted-foreground">Vendor Name</Label>
                    <div className="font-medium">{selectedVendor.vendor_name}</div>
                  </div>
                  <div className="space-y-2">
                    <Label className="text-sm font-medium text-muted-foreground">Email</Label>
                    <div className="text-sm">{selectedVendor.email}</div>
                  </div>
                  <div className="space-y-2">
                    <Label className="text-sm font-medium text-muted-foreground">Phone Number</Label>
                    <div className="text-sm">{selectedVendor.phone_number}</div>
                  </div>
                  {selectedVendor.work_details && (
                    <div className="space-y-2">
                      <Label className="text-sm font-medium text-muted-foreground">Work Details</Label>
                      <div className="text-sm">{selectedVendor.work_details}</div>
                    </div>
                  )}
                  <div className="space-y-2">
                    <Label className="text-sm font-medium text-muted-foreground">Outstanding Amount</Label>
                    <div className="text-lg font-bold text-orange-600">
                      ₹{Number(selectedVendor.outstanding_bill).toLocaleString('en-IN', { maximumFractionDigits: 2 })}
                    </div>
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="amountPaid">Amount Paid *</Label>
                    <Input
                      id="amountPaid"
                      type="number"
                      value={amountPaid}
                      onChange={(e) => setAmountPaid(e.target.value)}
                      placeholder="Enter amount paid"
                      min="0"
                      max={selectedVendor.outstanding_bill}
                      step="0.01"
                      disabled={isPaying}
                      required
                    />
                    <p className="text-xs text-muted-foreground">
                      Maximum: ₹{Number(selectedVendor.outstanding_bill).toLocaleString('en-IN', { maximumFractionDigits: 2 })}
                    </p>
                  </div>
                </div>
              </div>
            )}
            <DialogFooter>
              <Button
                variant="outline"
                onClick={() => {
                  setShowPaymentDialog(false);
                  setSelectedVendor(null);
                  setAmountPaid('');
                }}
                disabled={isPaying}
              >
                Cancel
              </Button>
              <Button onClick={handleSubmitPayment} disabled={isPaying}>
                {isPaying ? (
                  <>
                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                    Processing...
                  </>
                ) : (
                  'Submit Payment'
                )}
              </Button>
            </DialogFooter>
          </DialogContent>
        </Dialog>
      </div>
    </DashboardLayout>
  );
}
