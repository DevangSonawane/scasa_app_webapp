import { useState, useEffect, useRef } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Badge } from '@/components/ui/badge';
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from '@/components/ui/alert-dialog';
import { Search, Plus, Edit, Trash2, Eye, Users, Loader2 } from 'lucide-react';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { useNavigate } from 'react-router-dom';
import { supabase } from '@/lib/supabase';
import { toast } from 'sonner';
import { getCurrentUser, isAdminOrReceptionist } from '@/lib/auth';
import { cn } from '@/lib/utils';

interface ResidentData {
  id: string;
  owner_name: string;
  flat_number: string;
  residency_type: 'owner-living' | 'rented';
  phone_number: string;
  email: string | null;
  residents_living: any[];
  created_at: string;
  rent_end_date?: string | null;
}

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

export default function Residents() {
  const navigate = useNavigate();
  const currentUser = getCurrentUser();
  const [residents, setResidents] = useState<ResidentData[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState('');
  const [filterStatus, setFilterStatus] = useState<'all' | 'active' | 'inactive'>('all');
  const [filterType, setFilterType] = useState<'all' | 'owner' | 'rented'>('all');
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [residentToDelete, setResidentToDelete] = useState<string | null>(null);

  // Fetch residents from Supabase
  useEffect(() => {
    fetchResidents();
  }, []);

  const fetchResidents = async () => {
    try {
      setIsLoading(true);
      const { data, error } = await supabase
        .from('residents')
        .select('*')
        .order('created_at', { ascending: false });

      if (error) {
        console.error('Error fetching residents:', error);
        toast.error('Failed to load residents');
        return;
      }

      setResidents(data || []);
    } catch (error) {
      console.error('Error:', error);
      toast.error('Failed to load residents');
    } finally {
      setIsLoading(false);
    }
  };

  // Get residency type display name
  const getResidencyTypeDisplay = (type: string) => {
    return type === 'owner-living' ? 'Owner Living' : 'Rented';
  };

  // Determine status based on rent end date (for rented) or default to active
  const getStatus = (resident: ResidentData): 'active' | 'inactive' => {
    if (resident.residency_type === 'rented' && resident.rent_end_date) {
      const endDate = new Date(resident.rent_end_date);
      const today = new Date();
      return endDate < today ? 'inactive' : 'active';
    }
    return 'active';
  };

  const filteredResidents = residents.filter(resident => {
    const matchesSearch = resident.owner_name.toLowerCase().includes(searchTerm.toLowerCase()) ||
      resident.flat_number.toLowerCase().includes(searchTerm.toLowerCase()) ||
      resident.phone_number.toLowerCase().includes(searchTerm.toLowerCase());
    const status = getStatus(resident);
    const matchesStatus = filterStatus === 'all' || status === filterStatus;
    const matchesType = filterType === 'all' ||
      (filterType === 'owner' && resident.residency_type === 'owner-living') ||
      (filterType === 'rented' && resident.residency_type === 'rented');
    return matchesSearch && matchesStatus && matchesType;
  });

  const handleViewDetails = (residentId: string) => {
    navigate(`/residents/${residentId}`);
  };

  const handleEdit = (residentId: string) => {
    navigate(`/residents/${residentId}/edit`);
  };

  const handleDeleteClick = (residentId: string) => {
    setResidentToDelete(residentId);
    setDeleteDialogOpen(true);
  };

  const handleDeleteConfirm = async () => {
    if (!residentToDelete) return;

    try {
      const { error } = await supabase
        .from('residents')
        .delete()
        .eq('id', residentToDelete);

      if (error) {
        console.error('Error deleting resident:', error);
        toast.error('Failed to delete resident');
        return;
      }

      toast.success('Resident deleted successfully');
      setDeleteDialogOpen(false);
      setResidentToDelete(null);
      fetchResidents(); // Refresh the list
    } catch (error) {
      console.error('Error:', error);
      toast.error('Failed to delete resident');
    }
  };

  return (
    <DashboardLayout>
      <div className="space-y-6">
        <div className="flex items-center justify-between">
          <div>
            <h1 className="text-3xl font-bold tracking-tight">Residents</h1>
            <p className="text-muted-foreground">
              Manage society residents and their information
            </p>
          </div>
          {isAdminOrReceptionist() && (
          <Button onClick={() => navigate('/residents/create')} className="bg-[#8c52ff] hover:bg-[#7a45e6] text-white">
            <Plus className="mr-2 h-4 w-4" />
            Add Resident
          </Button>
          )}
        </div>

        {/* Stats Cards */}
        <div className="grid gap-4 md:grid-cols-4">
          {[
            {
              title: 'Total Residents',
              value: residents.length,
              subtitle: 'Registered residents',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
            },
            {
              title: 'Active',
              value: residents.filter(r => getStatus(r) === 'active').length,
              subtitle: 'Currently active',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
            },
            {
              title: 'Owner Occupied',
              value: residents.filter(r => r.residency_type === 'owner-living').length,
              subtitle: 'Owner living',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
            },
            {
              title: 'Rented',
              value: residents.filter(r => r.residency_type === 'rented').length,
              subtitle: 'Rental properties',
              color: 'text-black',
              iconColor: 'text-[#8c52ff]',
            },
          ].map((card, idx) => (
            <Card
              key={card.title}
              className="relative overflow-hidden border border-black/10 shadow-sm transition-all duration-200 hover:-translate-y-1 hover:shadow-lg hover:border-[#8c52ff]/30"
            >
              <div
                className={cn(
                  'absolute left-0 top-0 h-full w-1',
                  'bg-[#8c52ff]'
                )}
              />
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                <CardTitle className="text-sm font-semibold text-black">{card.title}</CardTitle>
                <Users className={cn('h-4 w-4', card.iconColor)} />
            </CardHeader>
              <CardContent className="space-y-1">
                <div className={cn('text-3xl font-bold tracking-tight', card.color)}>
                  <CountUpNumber value={card.value} />
              </div>
                <p className="text-xs text-muted-foreground">{card.subtitle}</p>
            </CardContent>
          </Card>
          ))}
        </div>

        {/* Filters */}
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center space-x-4">
              <div className="relative flex-1 max-w-sm">
                <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                <Input
                  placeholder="Search residents or flat number..."
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                  className="pl-10"
                />
              </div>
              <Select value={filterStatus} onValueChange={(value: 'all' | 'active' | 'inactive') => setFilterStatus(value)}>
                <SelectTrigger className="w-[180px]">
                  <SelectValue placeholder="Filter by status" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Status</SelectItem>
                  <SelectItem value="active">Active</SelectItem>
                  <SelectItem value="inactive">Inactive</SelectItem>
                </SelectContent>
              </Select>
              <Select value={filterType} onValueChange={(value: 'all' | 'owner' | 'rented') => setFilterType(value)}>
                <SelectTrigger className="w-[180px]">
                  <SelectValue placeholder="Filter by type" />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="all">All Types</SelectItem>
                  <SelectItem value="owner">Owner Living</SelectItem>
                  <SelectItem value="rented">Rented</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </CardContent>
        </Card>

        {/* Residents Table */}
        <Card>
          <CardContent className="p-0">
            {isLoading ? (
              <div className="flex items-center justify-center py-12">
                <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
                <span className="ml-2 text-muted-foreground">Loading residents...</span>
              </div>
            ) : (
            <Table>
              <TableHeader>
                <TableRow>
                    <TableHead className="w-[250px]">Owner Name</TableHead>
                  <TableHead>Flat Number</TableHead>
                  <TableHead>Residency Type</TableHead>
                  <TableHead>Phone Number</TableHead>
                  <TableHead>Status</TableHead>
                    <TableHead>Registered Date</TableHead>
                    <TableHead>Residents Count</TableHead>
                  <TableHead className="text-right">Actions</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                  {filteredResidents.length === 0 ? (
                    <TableRow>
                      <TableCell colSpan={8} className="text-center py-12">
                        <Users className="mx-auto h-12 w-12 text-muted-foreground" />
                        <h3 className="mt-2 text-sm font-semibold text-foreground">No residents found</h3>
                        <p className="mt-1 text-sm text-muted-foreground">
                          {searchTerm ? 'Try adjusting your search terms.' : 'Get started by adding a new resident.'}
                        </p>
                      </TableCell>
                    </TableRow>
                  ) : (
                    filteredResidents.map((resident) => {
                      const status = getStatus(resident);
                      const residentsCount = resident.residents_living?.length || 0;
                      return (
                  <TableRow key={resident.id} className="hover:bg-muted/50">
                    <TableCell className="font-medium">
                      <button
                        onClick={() => handleViewDetails(resident.id)}
                        className="text-left hover:underline focus:outline-none"
                      >
                              {resident.owner_name}
                      </button>
                    </TableCell>
                    <TableCell>
                      <button
                        onClick={() => handleViewDetails(resident.id)}
                        className="hover:underline focus:outline-none"
                      >
                              <Badge variant="outline">{resident.flat_number}</Badge>
                      </button>
                    </TableCell>
                    <TableCell>
                            <Badge variant={resident.residency_type === 'owner-living' ? 'default' : 'secondary'}>
                              {getResidencyTypeDisplay(resident.residency_type)}
                      </Badge>
                    </TableCell>
                          <TableCell>{resident.phone_number}</TableCell>
                    <TableCell>
                            <Badge variant={status === 'active' ? 'default' : 'secondary'}>
                              {status}
                      </Badge>
                    </TableCell>
                          <TableCell>{new Date(resident.created_at).toLocaleDateString()}</TableCell>
                          <TableCell>
                            <Badge variant="outline">{residentsCount} resident(s)</Badge>
                          </TableCell>
                    <TableCell className="text-right">
                      <div className="flex items-center justify-end space-x-2">
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleViewDetails(resident.id)}
                        >
                          <Eye className="h-4 w-4" />
                        </Button>
                              {isAdminOrReceptionist() && (
                                <>
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleEdit(resident.id)}
                        >
                          <Edit className="h-4 w-4" />
                        </Button>
                        <Button
                          variant="outline"
                          size="sm"
                                onClick={() => handleDeleteClick(resident.id)}
                        >
                          <Trash2 className="h-4 w-4" />
                        </Button>
                                </>
                              )}
                      </div>
                    </TableCell>
                  </TableRow>
                      );
                    })
                  )}
              </TableBody>
            </Table>
            )}
          </CardContent>
        </Card>

        {!isLoading && filteredResidents.length === 0 && residents.length === 0 && (
          <div className="text-center py-12">
            <Users className="mx-auto h-12 w-12 text-muted-foreground" />
            <h3 className="mt-2 text-sm font-semibold text-foreground">No residents found</h3>
            <p className="mt-1 text-sm text-muted-foreground">
              Get started by adding a new resident.
            </p>
            {isAdminOrReceptionist() && (
              <Button onClick={() => navigate('/residents/create')} className="mt-4 bg-[#8c52ff] hover:bg-[#7a45e6] text-white">
                <Plus className="mr-2 h-4 w-4" />
                Add Resident
              </Button>
            )}
          </div>
        )}

        {/* Delete Confirmation Dialog */}
        <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
          <AlertDialogContent>
            <AlertDialogHeader>
              <AlertDialogTitle>Are you sure?</AlertDialogTitle>
              <AlertDialogDescription>
                This action cannot be undone. This will permanently delete the resident
                and all associated data from the database.
              </AlertDialogDescription>
            </AlertDialogHeader>
            <AlertDialogFooter>
              <AlertDialogCancel onClick={() => setResidentToDelete(null)}>
                Cancel
              </AlertDialogCancel>
              <AlertDialogAction
                onClick={handleDeleteConfirm}
                className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
              >
                Delete
              </AlertDialogAction>
            </AlertDialogFooter>
          </AlertDialogContent>
        </AlertDialog>
      </div>
    </DashboardLayout>
  );
}